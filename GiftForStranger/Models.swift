import Foundation
import SwiftUI
import UIKit

// MARK: - Gift

enum GiftCategory: String, CaseIterable, Identifiable, Codable {
    case kind
    case dua
    case code
    case other

    var id: String { rawValue }
}

/// The backend may hand back gift ids as numbers or strings; keep whichever
/// form arrived and send it back in the same form.
enum GiftID: Codable, Equatable, Hashable {
    case int(Int)
    case string(String)

    var stringValue: String {
        switch self {
        case .int(let value): return String(value)
        case .string(let value): return value
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let value = try? container.decode(Int.self) {
            self = .int(value)
        } else {
            self = .string(try container.decode(String.self))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .int(let value): try container.encode(value)
        case .string(let value): try container.encode(value)
        }
    }
}

struct Gift: Codable, Equatable, Identifiable {
    let id: GiftID
    let category: GiftCategory
    let body: String
    /// Whether the recipient has sent the anonymous "you made me happy".
    var thanked: Bool = false
    /// Envelope design chosen by the sender.
    var design: EnvelopeDesign = .classic

    private enum CodingKeys: String, CodingKey {
        case id, category, body, thanked, design
    }

    init(id: GiftID, category: GiftCategory, body: String,
         thanked: Bool = false, design: EnvelopeDesign = .classic) {
        self.id = id
        self.category = category
        self.body = body
        self.thanked = thanked
        self.design = design
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(GiftID.self, forKey: .id)
        // An unknown category from the server should never break the letter.
        let raw = try container.decodeIfPresent(String.self, forKey: .category) ?? "other"
        category = GiftCategory(rawValue: raw) ?? .other
        body = try container.decode(String.self, forKey: .body)
        thanked = try container.decodeIfPresent(Bool.self, forKey: .thanked) ?? false
        design = EnvelopeDesign.from(
            try container.decodeIfPresent(String.self, forKey: .design))
    }
}

// MARK: - Saved collection (on this device only)

struct SavedGift: Codable, Equatable, Identifiable {
    var gift: Gift
    /// Internal ordering only; never displayed (the app shows no dates).
    var receivedAt: TimeInterval
    var id: GiftID { gift.id }
}

/// Received gifts, kept locally so a kind word can be re-read on a hard
/// day. Nothing here leaves the phone.
final class CollectionStore: ObservableObject {
    static let shared = CollectionStore()

    @Published private(set) var items: [SavedGift] = []

    private let key = "savedGifts.v1"

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([SavedGift].self, from: data) {
            items = decoded.sorted { $0.receivedAt > $1.receivedAt }
        }
    }

    func save(_ gift: Gift) {
        if let index = items.firstIndex(where: { $0.id == gift.id }) {
            // Refresh the thanked flag without moving the letter.
            if items[index].gift.thanked != gift.thanked {
                items[index].gift.thanked = gift.thanked
                persist()
            }
            return
        }
        items.insert(SavedGift(gift: gift, receivedAt: Date().timeIntervalSince1970), at: 0)
        persist()
    }

    func markThanked(_ id: GiftID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].gift.thanked = true
        persist()
    }

    func remove(_ id: GiftID) {
        items.removeAll { $0.id == id }
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

// MARK: - Anonymous device identity

enum DeviceIdentity {
    private static let key = "anonymousDeviceID"

    /// A random UUID generated once and kept on this device only.
    /// It is never tied to a name, account, or email.
    static var current: String {
        if let existing = UserDefaults.standard.string(forKey: key), !existing.isEmpty {
            return existing
        }
        let fresh = UUID().uuidString
        UserDefaults.standard.set(fresh, forKey: key)
        return fresh
    }
}

// MARK: - API

enum APIError: Error {
    case emptyQueue
    case alreadyOpened(Gift)
    case alreadySent
    case moderation(reason: String)
    case blocked
    case rateLimited
    case network
    case server
}

struct ServerState: Decodable {
    var canOpen: Bool = false
    var canSend: Bool = false
    var sentToday: Bool = false
    var openedToday: Bool = false
    var openedGift: Gift? = nil
    var queueSize: Int = 0
    var streak: Int = 0
    var thanksUnseen: Bool = false
    var thankedTotal: Int = 0
    var isPlus: Bool = false
    var opensUsed: Int = 0
    var sendsUsed: Int = 0
    var openLimit: Int = 1
    var sendLimit: Int = 1
    var adOpensLeft: Int = 0
    var adSendsLeft: Int = 0

    private enum CodingKeys: String, CodingKey {
        case canOpen, canSend, sentToday, openedToday, openedGift, queueSize
        case streak, thanksUnseen, thankedTotal, isPlus
        case opensUsed, sendsUsed, openLimit, sendLimit, adOpensLeft, adSendsLeft
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        canOpen = try container.decodeIfPresent(Bool.self, forKey: .canOpen) ?? false
        canSend = try container.decodeIfPresent(Bool.self, forKey: .canSend) ?? false
        sentToday = try container.decodeIfPresent(Bool.self, forKey: .sentToday) ?? false
        openedToday = try container.decodeIfPresent(Bool.self, forKey: .openedToday)
            ?? (openedGift != nil)
        openedGift = try container.decodeIfPresent(Gift.self, forKey: .openedGift)
        if openedGift != nil { openedToday = true }
        queueSize = try container.decodeIfPresent(Int.self, forKey: .queueSize) ?? 0
        streak = try container.decodeIfPresent(Int.self, forKey: .streak) ?? 0
        thanksUnseen = try container.decodeIfPresent(Bool.self, forKey: .thanksUnseen) ?? false
        thankedTotal = try container.decodeIfPresent(Int.self, forKey: .thankedTotal) ?? 0
        isPlus = try container.decodeIfPresent(Bool.self, forKey: .isPlus) ?? false
        opensUsed = try container.decodeIfPresent(Int.self, forKey: .opensUsed) ?? 0
        sendsUsed = try container.decodeIfPresent(Int.self, forKey: .sendsUsed) ?? 0
        openLimit = try container.decodeIfPresent(Int.self, forKey: .openLimit) ?? 1
        sendLimit = try container.decodeIfPresent(Int.self, forKey: .sendLimit) ?? 1
        adOpensLeft = try container.decodeIfPresent(Int.self, forKey: .adOpensLeft) ?? 0
        adSendsLeft = try container.decodeIfPresent(Int.self, forKey: .adSendsLeft) ?? 0
    }
}

private struct OpenResponse: Decodable {
    var gift: Gift?
    var error: String?
}

private struct SendResponse: Decodable {
    var error: String?
    var reason: String?
    var streak: Int?
}

/// Published legal pages (also used in the App Store listing).
enum LegalURLs {
    static let home = URL(string: "https://deathcreationmachine.github.io/gift-for-stranger/")!
    static let privacy = URL(string: "https://deathcreationmachine.github.io/gift-for-stranger/privacy.html")!
    static let terms = URL(string: "https://deathcreationmachine.github.io/gift-for-stranger/terms.html")!
    static let support = URL(string: "https://deathcreationmachine.github.io/gift-for-stranger/support.html")!
}

struct APIClient {
    static let baseURL = URL(string: "https://gift-for-stranger-api.abdulrahman-apps.workers.dev")!

    private var device: String { DeviceIdentity.current }

    func fetchState() async throws -> ServerState {
        var components = URLComponents(url: Self.baseURL.appendingPathComponent("state"),
                                       resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "device", value: device)]
        let (data, status) = try await perform(URLRequest(url: components.url!))
        guard status == 200, let state = try? JSONDecoder().decode(ServerState.self, from: data) else {
            throw APIError.server
        }
        return state
    }

    func openGift(category: GiftCategory? = nil) async throws -> Gift {
        var payload = ["device": device]
        if let category { payload["category"] = category.rawValue }
        let (data, status) = try await post(path: "open", body: payload)
        let response = try? JSONDecoder().decode(OpenResponse.self, from: data)
        switch status {
        case 200:
            if let gift = response?.gift { return gift }
            throw APIError.server
        case 409:
            if let gift = response?.gift { throw APIError.alreadyOpened(gift) }
            throw APIError.server
        case 404:
            throw APIError.emptyQueue
        case 429:
            throw APIError.rateLimited
        default:
            throw APIError.server
        }
    }

    /// Returns the kindness streak after this send, when the server says.
    func sendGift(category: GiftCategory, body: String,
                  design: EnvelopeDesign, ownedDesigns: [String]) async throws -> Int? {
        let payload = SendPayload(device: device, category: category.rawValue,
                                  body: body, design: design.rawValue,
                                  ownedDesigns: ownedDesigns)
        let (data, status) = try await post(path: "send", encodable: payload)
        let response = try? JSONDecoder().decode(SendResponse.self, from: data)
        switch status {
        case 200:
            return response?.streak
        case 409:
            throw APIError.alreadySent
        case 422:
            throw APIError.moderation(reason: response?.reason ?? "unknown")
        case 403:
            throw APIError.blocked
        case 429:
            throw APIError.rateLimited
        default:
            throw APIError.server
        }
    }

    func report(giftID: GiftID, reason: String) async throws {
        let payload = ReportPayload(device: device, giftId: giftID, reason: reason)
        let (_, status) = try await post(path: "report", encodable: payload)
        guard status == 200 else { throw APIError.server }
    }

    func block(giftID: GiftID) async throws {
        let payload = BlockPayload(device: device, giftId: giftID)
        let (_, status) = try await post(path: "block", encodable: payload)
        guard status == 200 else { throw APIError.server }
    }

    /// Anonymous "you made me happy" for the gift's sender. Once per gift;
    /// the server treats a repeat as success.
    func thank(giftID: GiftID) async throws {
        let payload = BlockPayload(device: device, giftId: giftID)
        let (_, status) = try await post(path: "thank", encodable: payload)
        guard status == 200 else { throw APIError.server }
    }

    /// Called only after Appodeal's verified-finish callback.
    func adGrant(kind: String) async throws {
        let (_, status) = try await post(path: "ad-grant",
                                         body: ["device": device, "kind": kind])
        guard status == 200 else { throw APIError.server }
    }

    /// Sync the verified StoreKit Plus entitlement to the backend so
    /// daily limits, category choice, and longer gifts can be enforced.
    func plusClaim(productID: String, expiresAt: Date, jws: String?) async throws {
        let payload = PlusClaimPayload(
            device: device, productId: productID,
            expiresAt: Int(expiresAt.timeIntervalSince1970 * 1000), jws: jws)
        let (_, status) = try await post(path: "plus-claim", encodable: payload)
        guard status == 200 else { throw APIError.server }
    }

    private struct PlusClaimPayload: Encodable {
        let device: String
        let productId: String
        let expiresAt: Int
        let jws: String?
    }

    func thanksSeen() async throws {
        let (_, status) = try await post(path: "thanks-seen", body: ["device": device])
        guard status == 200 else { throw APIError.server }
    }

    // MARK: Transport

    private struct SendPayload: Encodable {
        let device: String
        let category: String
        let body: String
        let design: String
        let ownedDesigns: [String]
    }

    private struct ReportPayload: Encodable {
        let device: String
        let giftId: GiftID
        let reason: String
    }

    private struct BlockPayload: Encodable {
        let device: String
        let giftId: GiftID
    }

    private func post(path: String, body: [String: String]) async throws -> (Data, Int) {
        var request = URLRequest(url: Self.baseURL.appendingPathComponent(path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        return try await perform(request)
    }

    private func post<T: Encodable>(path: String, encodable: T) async throws -> (Data, Int) {
        var request = URLRequest(url: Self.baseURL.appendingPathComponent(path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode(encodable)
        return try await perform(request)
    }

    private func perform(_ request: URLRequest) async throws -> (Data, Int) {
        var request = request
        request.timeoutInterval = 20
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            return (data, status)
        } catch {
            throw APIError.network
        }
    }
}

// MARK: - Settings

@MainActor
final class AppSettings: ObservableObject {
    @Published var languagePref: LanguagePref {
        didSet { UserDefaults.standard.set(languagePref.rawValue, forKey: "languagePref") }
    }
    @Published var themePref: ThemePref {
        didSet { UserDefaults.standard.set(themePref.rawValue, forKey: "themePref") }
    }
    @Published var agreedToTerms: Bool {
        didSet { UserDefaults.standard.set(agreedToTerms, forKey: "agreedToTerms") }
    }

    init() {
        let defaults = UserDefaults.standard
        // Arabic-first, and the near-black look first; both changeable in Settings.
        languagePref = LanguagePref(rawValue: defaults.string(forKey: "languagePref") ?? "") ?? .system
        themePref = ThemePref(rawValue: defaults.string(forKey: "themePref") ?? "") ?? .light
        agreedToTerms = defaults.bool(forKey: "agreedToTerms")
    }

    var lang: Lang { languagePref.resolved }
    var l10n: L10n { L10n(lang: lang) }
}

// MARK: - App state

@MainActor
final class AppState: ObservableObject {
    enum Phase: Equatable {
        case loading
        case ready
        case failed
    }

    @Published private(set) var phase: Phase = .loading
    @Published private(set) var canOpen = false
    @Published private(set) var canSend = false
    @Published private(set) var sentToday = false
    @Published private(set) var openedGift: Gift?
    @Published private(set) var openedToday = false
    @Published private(set) var queueSize = 0
    @Published private(set) var streak = 0
    @Published private(set) var thanksUnseen = false
    @Published private(set) var thankedTotal = 0
    @Published private(set) var isPlus = false
    @Published private(set) var opensUsed = 0
    @Published private(set) var sendsUsed = 0
    @Published private(set) var openLimit = 1
    @Published private(set) var sendLimit = 1
    @Published private(set) var adOpensLeft = 0
    @Published private(set) var adSendsLeft = 0

    private let api = APIClient()
    private var hasLoadedOnce = false

    var alreadyOpenedToday: Bool { openedToday }
    var queueIsEmpty: Bool { phase == .ready && !canOpen && !openedToday }

    func load() async {
        if !hasLoadedOnce { phase = .loading }
        do {
            let state = try await api.fetchState()
            apply(state)
            phase = .ready
            hasLoadedOnce = true
        } catch {
            if !hasLoadedOnce { phase = .failed }
        }
    }

    private func apply(_ state: ServerState) {
        canOpen = state.canOpen
        canSend = state.canSend
        sentToday = state.sentToday
        openedToday = state.openedToday
        openedGift = state.openedGift
        queueSize = state.queueSize
        streak = state.streak
        thanksUnseen = state.thanksUnseen
        thankedTotal = state.thankedTotal
        isPlus = state.isPlus
        opensUsed = state.opensUsed
        sendsUsed = state.sendsUsed
        openLimit = state.openLimit
        sendLimit = state.sendLimit
        adOpensLeft = state.adOpensLeft
        adSendsLeft = state.adSendsLeft
        if let gift = state.openedGift {
            CollectionStore.shared.save(gift)
        }
    }

    /// Opens today's gift. On success (or if it was already opened) the gift
    /// is stored locally and returned so the view can play the animation.
    func openGift(category: GiftCategory? = nil) async throws -> Gift {
        do {
            let gift = try await api.openGift(category: category)
            openedGift = gift
            openedToday = true
            opensUsed += 1
            canOpen = opensUsed < openLimit
            CollectionStore.shared.save(gift)
            return gift
        } catch APIError.alreadyOpened(let gift) {
            openedGift = gift
            openedToday = true
            canOpen = false
            CollectionStore.shared.save(gift)
            return gift
        } catch APIError.emptyQueue {
            canOpen = false
            queueSize = 0
            throw APIError.emptyQueue
        }
    }

    /// Returns the kindness streak after this send, when the server says.
    func sendGift(category: GiftCategory, body: String,
                  design: EnvelopeDesign, ownedDesigns: [String]) async throws -> Int? {
        do {
            let streak = try await api.sendGift(category: category, body: body,
                                                design: design,
                                                ownedDesigns: ownedDesigns)
            sentToday = true
            canSend = false
            return streak
        } catch APIError.alreadySent {
            sentToday = true
            canSend = false
            throw APIError.alreadySent
        }
    }

    func report(gift: Gift, reason: String) async throws {
        try await api.report(giftID: gift.id, reason: reason)
        forget(gift)
    }

    func block(gift: Gift) async throws {
        try await api.block(giftID: gift.id)
        forget(gift)
        await load()
    }

    /// A reported/blocked gift leaves the collection and is never re-shown;
    /// today's open stays spent.
    private func forget(_ gift: Gift) {
        CollectionStore.shared.remove(gift.id)
        if openedGift?.id == gift.id { openedGift = nil }
    }

    func thank(gift: Gift) async throws {
        try await api.thank(giftID: gift.id)
        if openedGift?.id == gift.id { openedGift?.thanked = true }
        CollectionStore.shared.markThanked(gift.id)
    }

    /// Called only after Appodeal's verified-finish callback; refreshes
    /// limits so the extra open/send shows immediately.
    func adGrant(kind: String) async throws {
        try await api.adGrant(kind: kind)
        await load()
    }

    /// Syncs the verified StoreKit Plus entitlement to the backend, then
    /// refreshes server state (limits, Plus flag).
    func syncPlus(productID: String?, expiresAt: Date?, jws: String?) async {
        if let productID, let expiresAt {
            try? await api.plusClaim(productID: productID,
                                     expiresAt: expiresAt, jws: jws)
        }
        await load()
    }

    func dismissThanks() {
        thanksUnseen = false
        Task { try? await api.thanksSeen() }
    }
}

// MARK: - Haptics

enum Haptics {
    static func sealBreak() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func flapOpen() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.7)
    }

    static func letterArrived() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func gentleTap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
