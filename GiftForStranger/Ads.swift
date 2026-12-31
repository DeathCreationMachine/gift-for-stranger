import AppTrackingTransparency
import Foundation
import SwiftUI
import UIKit

#if canImport(Appodeal)
import Appodeal
#endif

/// Appodeal configuration for هدية لغريب — REWARDED VIDEO ONLY.
/// No banner, no interstitial, ever: this is a quiet place.
///
/// Appodeal app 793513 (bundle com.abdulrahman.giftforstranger,
/// deathcreationmachine@gmail.com), Rewarded Video only. Placements
/// "extraOpen" / "extraSend" are passed via the SDK placement
/// parameter at show time. Ad buttons appear only when an ad is
/// actually loaded — never a fake ad or a dead button.
enum AdsConfig {
    static let appodealAppKey = "323514ac0384becf1d0ed6d96687e99b768341cf0b6ec063"
    static var adsConfigured: Bool {
        !appodealAppKey.hasPrefix("TODO") && appodealAppKey.count >= 20
    }
}

enum RewardedPlacement: String {
    case extraOpen
    case extraSend
}

/// Rewarded ads for one extra envelope open / one extra send.
/// A reward is granted only from Appodeal's verified-finish callback;
/// the server then enforces the daily caps (2 + 2). Plus members
/// never see ads.
@MainActor
final class AdsManager: NSObject, ObservableObject {
    enum State: Equatable {
        case notConfigured
        case loading
        case ready
        case showing
        case failed
    }

    @Published private(set) var state: State = .notConfigured
    /// Plus removes ads entirely.
    @Published var adsRemoved = false {
        didSet { if adsRemoved, state == .ready { state = .loading } }
    }

    var rewardedReady: Bool { state == .ready && !adsRemoved }

    private var pendingCompletion: (@MainActor (Bool) -> Void)?
    private var rewardEarned = false
    private var isStarted = false
    private var isInitialized = false
    private var readinessTimer: Timer?
    private var retryTask: Task<Void, Never>?

    private var rootViewController: UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?.rootViewController
    }

    /// LAZY start — crash fix: the ad SDK is never touched at launch.
    /// It initializes only when the user taps an extra-gift ad button,
    /// so a misbehaving ad adapter can never stop the app opening.
    func start() {
        guard !isStarted, AdsConfig.adsConfigured, !adsRemoved else { return }
        #if canImport(Appodeal)
        isStarted = true
        state = .loading
        Task {
            guard !adsRemoved,
                  UIApplication.shared.applicationState == .active else { return }
            _ = await ATTrackingManager.requestTrackingAuthorization()
            initializeSDK()
        }
        #endif
    }

    /// Starts the SDK on demand and waits (bounded) for a rewarded ad.
    func prepareAndWait() async -> Bool {
        if rewardedReady { return true }
        guard AdsConfig.adsConfigured, !adsRemoved else { return false }
        start()
        for _ in 0..<40 {
            if rewardedReady { return true }
            if state == .failed { return false }
            try? await Task.sleep(nanoseconds: 500_000_000)
        }
        return rewardedReady
    }

    private func initializeSDK() {
        #if canImport(Appodeal)
        Appodeal.setInitializationDelegate(self)
        Appodeal.setRewardedVideoDelegate(self)
        // Rewarded only. Test mode deliberately NOT enabled.
        Appodeal.initialize(withApiKey: AdsConfig.appodealAppKey,
                            types: [.rewardedVideo])
        startReadinessPolling()
        #endif
    }

    private func startReadinessPolling() {
        readinessTimer?.invalidate()
        var elapsed = 0
        readinessTimer = Timer.scheduledTimer(withTimeInterval: 3,
                                              repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                elapsed += 3
                if !self.isInitialized && elapsed >= 12 {
                    self.isInitialized = true
                }
                self.syncReadiness()
                if elapsed >= 300 {
                    self.readinessTimer?.invalidate()
                    self.readinessTimer = nil
                }
            }
        }
    }

    private func syncReadiness() {
        #if canImport(Appodeal)
        guard isInitialized, !adsRemoved else { return }
        if state == .loading || state == .failed {
            if Appodeal.isReadyForShow(with: .rewardedVideo) {
                state = .ready
            }
        }
        #endif
    }

    private func cacheRewarded() {
        #if canImport(Appodeal)
        if isInitialized { Appodeal.cacheAd(.rewardedVideo) }
        #endif
    }

    /// Returns true only after a real rewarded ad's verified finish.
    func showRewarded(placement: RewardedPlacement,
                      completion: @escaping @MainActor (Bool) -> Void) {
        guard rewardedReady, pendingCompletion == nil else {
            completion(false)
            return
        }
        #if canImport(Appodeal)
        guard Appodeal.isReadyForShow(with: .rewardedVideo),
              let root = rootViewController else {
            state = .loading
            cacheRewarded()
            completion(false)
            return
        }
        pendingCompletion = completion
        rewardEarned = false
        state = .showing
        Appodeal.showAd(.rewardedVideo, forPlacement: placement.rawValue,
                        rootViewController: root)
        startWatchdog()
        #else
        completion(false)
        #endif
    }

    private func startWatchdog() {
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 180_000_000_000)
            guard let self, self.state == .showing else { return }
            completeRewarded(rewarded: rewardEarned)
        }
    }

    /// Exactly-once completion; only a verified reward grants.
    func completeRewarded(rewarded: Bool) {
        guard state == .showing, let completion = pendingCompletion else { return }
        pendingCompletion = nil
        rewardEarned = false
        state = .loading
        cacheRewarded()
        completion(rewarded)
    }

    func markLoaded() {
        if state == .loading || state == .failed { state = .ready }
    }

    func markFailed() {
        if state == .showing {
            let completion = pendingCompletion
            pendingCompletion = nil
            rewardEarned = false
            state = .failed
            completion?(false)
        } else if state != .notConfigured {
            state = .failed
        }
        retryTask?.cancel()
        retryTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 60_000_000_000)
            guard let self, !Task.isCancelled, self.state == .failed else { return }
            self.state = .loading
            self.cacheRewarded()
        }
    }
}

#if canImport(Appodeal)
extension AdsManager: AppodealInitializationDelegate {
    nonisolated func appodealSDKDidInitialize() {
        Task { @MainActor in
            isInitialized = true
            syncReadiness()
        }
    }
}

extension AdsManager: AppodealRewardedVideoDelegate {
    nonisolated func rewardedVideoDidLoadAdIsPrecache(_ precache: Bool) {
        Task { @MainActor in markLoaded() }
    }
    nonisolated func rewardedVideoDidFailToLoadAd() {
        Task { @MainActor in markFailed() }
    }
    nonisolated func rewardedVideoDidFailToPresentWithError(_ error: Error) {
        Task { @MainActor in
            if state == .showing { completeRewarded(rewarded: false) }
        }
    }
    nonisolated func rewardedVideoDidPresent() {}
    /// The ONLY verified-reward signal.
    nonisolated func rewardedVideoDidFinish(_ rewardAmount: Float,
                                            name rewardName: String?) {
        Task { @MainActor in
            rewardEarned = true
            if state == .showing { completeRewarded(rewarded: true) }
        }
    }
    nonisolated func rewardedVideoWillDismissAndWasFullyWatched(
        _ wasFullyWatched: Bool) {
        Task { @MainActor in
            guard state == .showing else { return }
            if rewardEarned {
                completeRewarded(rewarded: true)
            } else if wasFullyWatched {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                if state == .showing {
                    completeRewarded(rewarded: rewardEarned)
                }
            } else {
                completeRewarded(rewarded: false)
            }
        }
    }
    nonisolated func rewardedVideoDidClick() {}
    nonisolated func rewardedVideoDidExpired() {
        Task { @MainActor in
            if state == .ready {
                state = .loading
                cacheRewarded()
            }
        }
    }
}
#endif
