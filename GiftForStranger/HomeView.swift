import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var ads: AdsManager
    @Environment(\.l10n) private var l
    @Environment(\.colorScheme) private var colorScheme

    @State private var progress: OpeningProgress = .sealed
    @State private var chosenCategory: GiftCategory?
    @State private var showShop = false
    @State private var adWorking = false
    @State private var isOpening = false
    @State private var letterGift: Gift?
    @State private var showCompose = false
    @State private var showSettings = false
    @State private var showCollection = false
    @State private var composeAfterLetter = false
    @State private var alertText: String?
    @State private var showAlert = false

    private var palette: Palette { Palette(colorScheme) }

    var body: some View {
        ZStack {
            palette.background.ignoresSafeArea()
            heroGlow

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    topBar
                    hero
                    actionArea
                    if state.thanksUnseen {
                        thanksBanner
                            .padding(.top, 26)
                    }
                    leaveGiftCard
                        .padding(.top, 34)
                    if !store.isPlus {
                        plusUpsell
                            .padding(.top, 18)
                    }
                    howItWorks
                        .padding(.top, 44)
                    privacyCard
                        .padding(.top, 30)
                    footer
                        .padding(.top, 40)
                        .padding(.bottom, 34)
                }
                .padding(.horizontal, 24)
            }
            .refreshable { await state.load() }
        }
        .task {
            store.onEntitlementsChanged = { [weak state, weak store, weak ads] in
                guard let state, let store else { return }
                ads?.adsRemoved = store.isPlus
                Task {
                    await state.syncPlus(productID: store.plusProductID,
                                         expiresAt: store.plusExpiresAt,
                                         jws: store.plusJWS)
                }
            }
            ads.adsRemoved = store.isPlus
            // Ads start lazily on tap only (launch-crash fix).
            await state.load()
            syncRestingProgress()
        }
        .onChange(of: store.isPlus) { _, isPlus in
            ads.adsRemoved = isPlus
        }
        .onChange(of: state.openedGift) { _, _ in
            if !isOpening { syncRestingProgress() }
        }
        .sheet(item: $letterGift, onDismiss: letterDismissed) { gift in
            LetterView(gift: gift) {
                composeAfterLetter = true
                letterGift = nil
            }
            .environmentObject(state)
            .environmentObject(settings)
            .environmentObject(store)
            .environment(\.l10n, l)
            .environment(\.layoutDirection, settings.lang.layoutDirection)
            .preferredColorScheme(settings.themePref.colorScheme)
        }
        .sheet(isPresented: $showCompose, onDismiss: { Task { await state.load() } }) {
            ComposeView()
                .environmentObject(state)
                .environmentObject(settings)
                .environmentObject(store)
                .environmentObject(ads)
                .environment(\.l10n, l)
                .environment(\.layoutDirection, settings.lang.layoutDirection)
                .preferredColorScheme(settings.themePref.colorScheme)
        }
        .sheet(isPresented: $showCollection) {
            CollectionView()
                .environmentObject(state)
                .environmentObject(settings)
                .environmentObject(store)
                .environment(\.l10n, l)
                .environment(\.layoutDirection, settings.lang.layoutDirection)
                .preferredColorScheme(settings.themePref.colorScheme)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(settings)
                .environmentObject(store)
                .environment(\.l10n, l)
                .environment(\.layoutDirection, settings.lang.layoutDirection)
                .preferredColorScheme(settings.themePref.colorScheme)
        }
        .sheet(isPresented: $showShop) {
            ShopView()
                .environmentObject(store)
                .environmentObject(settings)
                .environment(\.l10n, l)
                .environment(\.layoutDirection, settings.lang.layoutDirection)
                .preferredColorScheme(settings.themePref.colorScheme)
        }
        .alert(alertText ?? "", isPresented: $showAlert) {
            Button(l.done, role: .cancel) {}
        }
    }

    // MARK: Background

    private var heroGlow: some View {
        ZStack {
            Circle()
                .fill(palette.gold.opacity(palette.isDark ? 0.07 : 0.10))
                .frame(width: 420, height: 420)
                .blur(radius: 70)
                .offset(y: -260)
            if palette.isDark {
                ForEach(Array(starSpots.enumerated()), id: \.offset) { _, spot in
                    Circle()
                        .fill(palette.gold.opacity(spot.opacity))
                        .frame(width: spot.size, height: spot.size)
                        .offset(x: spot.x, y: spot.y)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var starSpots: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double)] {
        [
            (-150, 90, 2.5, 0.5), (-96, 150, 2, 0.35), (132, 80, 2.5, 0.45),
            (168, 190, 2, 0.3), (-172, 260, 2, 0.28), (96, 130, 1.8, 0.4),
            (-60, 60, 1.8, 0.3), (58, 210, 2, 0.25),
        ]
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                WaxSeal(palette: palette, size: 32)
                Text(l.appName)
                    .font(.display(18, weight: .semibold))
                    .foregroundStyle(palette.textPrimary)
            }
            Spacer()
            Button {
                Haptics.gentleTap()
                showShop = true
            } label: {
                Image(systemName: "crown")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(palette.gold)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(palette.surface))
                    .overlay(Circle().strokeBorder(palette.gold.opacity(0.5), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(l.shop)
            Button {
                Haptics.gentleTap()
                showCollection = true
            } label: {
                Image(systemName: "heart.text.square")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(palette.textSecondary)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(palette.surface))
                    .overlay(Circle().strokeBorder(palette.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(l.collection)
            Button {
                Haptics.gentleTap()
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(palette.textSecondary)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(palette.surface))
                    .overlay(Circle().strokeBorder(palette.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(l.settings)
        }
        .padding(.top, 10)
    }

    // MARK: Hero

    private var hero: some View {
        VStack(spacing: 0) {
            Text(l.headline)
                .font(.display(l.lang == .ar ? 41 : 36, weight: .semibold))
                .foregroundStyle(palette.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(l.lang == .ar ? 10 : 5)
                .padding(.top, 30)

            GoldDivider(palette: palette)
                .padding(.top, 20)

            Text(l.subline)
                .font(.ui(16))
                .foregroundStyle(palette.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.top, 18)
                .padding(.horizontal, 6)

            if state.streak >= 1 {
                HStack(spacing: 7) {
                    Image(systemName: "flame")
                        .font(.system(size: 13, weight: .semibold))
                    Text(l.streakNote(state.streak))
                        .font(.ui(14, weight: .semibold))
                }
                .foregroundStyle(palette.gold)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(Capsule().fill(palette.surface))
                .overlay(Capsule().strokeBorder(palette.gold.opacity(0.4), lineWidth: 1))
                .padding(.top, 18)
                .accessibilityElement(children: .combine)
            }

            Image(progress.flap > 0.5 ? "HeroOpen" : "HeroSealed")
                .resizable().scaledToFit()
                .frame(maxWidth: 280)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: palette.burgundy.opacity(0.18), radius: 18, y: 8)
                .padding(.top, 24)
                .accessibilityHidden(true)
            EnvelopeView(palette: palette, progress: progress,
                             design: state.openedGift?.design ?? store.effectiveDesign)
                .padding(.horizontal, 28)
                .padding(.top, 18)
        }
    }

    // MARK: Primary action states

    @ViewBuilder
    private var actionArea: some View {
        VStack(spacing: 14) {
            switch state.phase {
            case .loading:
                ProgressView()
                    .tint(palette.gold)
                Text(l.loadingNote)
                    .font(.ui(15))
                    .foregroundStyle(palette.textSecondary)

            case .failed:
                Text(l.offlineTitle)
                    .font(.display(20, weight: .semibold))
                    .foregroundStyle(palette.textPrimary)
                Text(l.offlineBody)
                    .font(.ui(15))
                    .foregroundStyle(palette.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                SecondaryButton(palette: palette, title: l.retry, systemImage: "arrow.clockwise") {
                    Task { await state.load() }
                }

            case .ready:
                if state.alreadyOpenedToday {
                    Text(l.openedTodayNote)
                        .font(.ui(15))
                        .foregroundStyle(palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                    if state.openedGift != nil {
                        PrimaryButton(palette: palette, title: l.readAgain, systemImage: "envelope.open") {
                            letterGift = state.openedGift
                        }
                    }
                    if state.adOpensLeft > 0 && !store.isPlus {
                        SecondaryButton(palette: palette, title: l.extraOpenAd,
                                        systemImage: "play.rectangle") {
                            watchAdForExtra(kind: "open", placement: .extraOpen)
                        }
                    }
                } else if state.canOpen {
                    if store.isPlus {
                        categoryPicker
                    }
                    PrimaryButton(
                        palette: palette,
                        title: isOpening ? l.openingGift : l.openGift,
                        systemImage: "envelope",
                        isLoading: isOpening
                    ) {
                        Task { await openCeremony() }
                    }
                } else if state.adOpensLeft > 0 && !store.isPlus {
                    Text(l.openedTodayNote)
                        .font(.ui(15))
                        .foregroundStyle(palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                    if state.openedGift != nil {
                        SecondaryButton(palette: palette, title: l.readAgain,
                                        systemImage: "envelope.open") {
                            letterGift = state.openedGift
                        }
                    }
                    PrimaryButton(palette: palette, title: l.extraOpenAd,
                                  systemImage: "play.rectangle",
                                  isLoading: adWorking) {
                        watchAdForExtra(kind: "open", placement: .extraOpen)
                    }
                } else {
                    Text(l.emptyQueueTitle)
                        .font(.display(20, weight: .semibold))
                        .foregroundStyle(palette.textPrimary)
                    Text(l.emptyQueueBody)
                        .font(.ui(15))
                        .foregroundStyle(palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                    SecondaryButton(palette: palette, title: l.checkAgain, systemImage: "arrow.clockwise") {
                        Task { await state.load() }
                    }
                }
            }
        }
        .padding(.top, 30)
        .frame(minHeight: 118, alignment: .top)
        .animation(.easeInOut(duration: 0.3), value: state.phase)
    }

    // MARK: A stranger thanked you

    private var thanksBanner: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: "heart.fill")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(palette.stampInk)
                .frame(width: 46, height: 46)
                .background(Circle().fill(palette.stampPink.opacity(0.35)))
            VStack(alignment: .leading, spacing: 4) {
                Text(l.thanksReceivedTitle)
                    .font(.display(19, weight: .semibold))
                    .foregroundStyle(palette.textPrimary)
                Text(l.thanksReceivedBody)
                    .font(.ui(15))
                    .foregroundStyle(palette.textSecondary)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Button {
                withAnimation(.easeInOut(duration: 0.3)) { state.dismissThanks() }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palette.textSecondary)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(l.close)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(palette.burgundySoft)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(palette.stampInk.opacity(0.35), lineWidth: 1)
        )
        .transition(.opacity)
    }

    // MARK: Leave a gift

    private var leaveGiftCard: some View {
        VStack(spacing: 0) {
            Image(systemName: state.canSend ? "gift" : "checkmark.seal")
                .font(.system(size: 26, weight: .light))
                .foregroundStyle(palette.gold)
            Text(state.canSend ? l.leaveGiftTitle : l.sentTodayTitle)
                .font(.display(21, weight: .semibold))
                .foregroundStyle(palette.textPrimary)
                .padding(.top, 12)
            Text(state.canSend ? l.leaveGiftBody : l.sentTodayBody)
                .font(.ui(15))
                .foregroundStyle(palette.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.top, 7)
            if state.canSend {
                SecondaryButton(palette: palette, title: l.leaveGiftButton, systemImage: "pencil.line") {
                    Haptics.gentleTap()
                    showCompose = true
                }
                .padding(.top, 18)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(palette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 1)
        )
    }

    private var categoryPicker: some View {
        VStack(spacing: 10) {
            Text(l.chooseCategoryTitle)
                .font(.ui(14.5, weight: .semibold))
                .foregroundStyle(palette.gold)
            HStack(spacing: 8) {
                categoryChip(nil, title: l.anyCategory)
                ForEach([GiftCategory.dua, .kind, .code]) { category in
                    categoryChip(category, title: l.categoryName(category))
                }
            }
        }
        .padding(.bottom, 4)
    }

    private func categoryChip(_ category: GiftCategory?, title: String) -> some View {
        Button {
            chosenCategory = category
            Haptics.gentleTap()
        } label: {
            CategoryChip(palette: palette, title: title,
                         selected: chosenCategory == category)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(chosenCategory == category ? [.isSelected] : [])
    }

    private var plusUpsell: some View {
        Button {
            Haptics.gentleTap()
            showShop = true
        } label: {
            HStack(spacing: 16) {
                WaxSeal(palette: palette, size: 44, design: .gold)
                VStack(alignment: .leading, spacing: 3) {
                    Text(l.plusUpsellTitle)
                        .font(.display(18, weight: .semibold))
                        .foregroundStyle(palette.textPrimary)
                    Text(l.plusUpsellBody)
                        .font(.ui(14))
                        .foregroundStyle(palette.textSecondary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.forward")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(palette.gold)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(palette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(palette.gold.opacity(0.5), lineWidth: 1.2)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(l.seePlus)
    }

    /// Rewarded ad -> server grant -> limits refresh. Grant happens
    /// only on Appodeal's verified finish, never on tap.
    private func watchAdForExtra(kind: String, placement: RewardedPlacement) {
        guard !adWorking else { return }
        adWorking = true
        Task { @MainActor in
            let ready = await ads.prepareAndWait()
            guard ready else {
                adWorking = false
                presentAlert(l.adUnavailable)
                return
            }
            showPreparedAd(kind: kind, placement: placement)
        }
    }

    private func showPreparedAd(kind: String, placement: RewardedPlacement) {
        ads.showRewarded(placement: placement) { rewarded in
            Task { @MainActor in
                if rewarded {
                    try? await state.adGrant(kind: kind)
                    Haptics.letterArrived()
                }
                adWorking = false
            }
        }
    }

    // MARK: How it works

    private var howItWorks: some View {
        VStack(spacing: 0) {
            Text(l.howItWorks)
                .font(.display(25, weight: .semibold))
                .foregroundStyle(palette.textPrimary)
            GoldDivider(palette: palette, width: 104)
                .padding(.top, 14)

            VStack(spacing: 0) {
                stepRow(number: 1, title: l.step1Title, body: l.step1Body)
                stepDivider
                stepRow(number: 2, title: l.step2Title, body: l.step2Body)
                stepDivider
                stepRow(number: 3, title: l.step3Title, body: l.step3Body)
            }
            .padding(.top, 10)
        }
    }

    private var stepDivider: some View {
        Rectangle()
            .fill(palette.hairline)
            .frame(height: 1)
            .padding(.leading, 58)
    }

    private func stepRow(number: Int, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Text(stepNumeral(number))
                .font(.display(19, weight: .semibold))
                .foregroundStyle(palette.gold)
                .frame(width: 42, height: 42)
                .overlay(Circle().strokeBorder(palette.gold.opacity(0.55), lineWidth: 1))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.display(18, weight: .semibold))
                    .foregroundStyle(palette.textPrimary)
                Text(body)
                    .font(.ui(15))
                    .foregroundStyle(palette.textSecondary)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 18)
        .accessibilityElement(children: .combine)
    }

    private func stepNumeral(_ number: Int) -> String {
        guard l.lang == .ar else { return String(number) }
        let arabicDigits = ["١", "٢", "٣"]
        return arabicDigits.indices.contains(number - 1) ? arabicDigits[number - 1] : String(number)
    }

    // MARK: Privacy + footer

    private var privacyCard: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: "lock.shield")
                .font(.system(size: 26, weight: .light))
                .foregroundStyle(palette.burgundy)
                .frame(width: 42, height: 42)
                .background(Circle().fill(palette.burgundySoft))
            VStack(alignment: .leading, spacing: 4) {
                Text(l.privacyCardTitle)
                    .font(.display(18, weight: .semibold))
                    .foregroundStyle(palette.textPrimary)
                Text(l.privacyCardBody)
                    .font(.ui(15))
                    .foregroundStyle(palette.textSecondary)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(palette.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 1)
        )
    }

    private var footer: some View {
        VStack(spacing: 10) {
            WaxSeal(palette: palette, size: 40)
            Text(l.madeWithKindness)
                .font(.display(15, weight: .medium))
                .foregroundStyle(palette.textSecondary)
            HStack(spacing: 6) {
                Text("© SQUiDSAiF")
                Text("·")
                if let mailURL = URL(string: "mailto:squidsaifsupport@gmail.com") {
                    Link("squidsaifsupport@gmail.com", destination: mailURL)
                }
            }
            .font(.ui(13))
            .foregroundStyle(palette.textFaint)
            .tint(palette.textFaint)
            .environment(\.layoutDirection, .leftToRight)
        }
    }

    // MARK: Opening ceremony

    private func syncRestingProgress() {
        withAnimation(.easeInOut(duration: 0.5)) {
            progress = state.alreadyOpenedToday ? .restingOpen : .sealed
        }
    }

    private func openCeremony() async {
        guard !isOpening else { return }
        isOpening = true
        do {
            let gift = try await state.openGift(category: store.isPlus ? chosenCategory : nil)

            Haptics.sealBreak()
            withAnimation(.easeIn(duration: 0.38)) { progress.seal = 1 }
            try? await Task.sleep(nanoseconds: 420_000_000)

            Haptics.flapOpen()
            withAnimation(.easeInOut(duration: 0.8)) { progress.flap = 1 }
            try? await Task.sleep(nanoseconds: 700_000_000)

            withAnimation(.spring(response: 0.85, dampingFraction: 0.78)) {
                progress.letter = 1
            }
            withAnimation(.easeOut(duration: 1.1)) { progress.sparkles = 1 }
            try? await Task.sleep(nanoseconds: 520_000_000)
            Haptics.letterArrived()
            try? await Task.sleep(nanoseconds: 620_000_000)

            letterGift = gift
        } catch APIError.emptyQueue {
            if store.isPlus && chosenCategory != nil {
                presentAlert(l.categoryEmptyBody)
            }
            syncRestingProgress()
            await state.load()
        } catch APIError.rateLimited {
            presentAlert(l.rateLimited)
        } catch APIError.network {
            presentAlert(l.offlineBody)
        } catch {
            presentAlert(l.genericError)
        }
        isOpening = false
    }

    private func letterDismissed() {
        withAnimation(.easeInOut(duration: 0.6)) {
            progress = state.alreadyOpenedToday ? .restingOpen : .sealed
        }
        if composeAfterLetter {
            composeAfterLetter = false
            showCompose = true
        }
    }

    private func presentAlert(_ text: String) {
        alertText = text
        showAlert = true
    }
}

// MARK: - Received letter

struct LetterView: View {
    let gift: Gift
    let onLeaveGift: () -> Void

    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.l10n) private var l
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var showReportDialog = false
    @State private var showBlockDialog = false
    @State private var isWorking = false
    @State private var outcome: Outcome?
    @State private var alertText: String?
    @State private var showAlert = false
    @State private var thanked = false
    @State private var shareImage: ShareImageItem?

    private enum Outcome { case reported, blocked }

    private var palette: Palette { Palette(colorScheme) }
    private var dc: DesignColors { gift.design.colors }

    var body: some View {
        ZStack {
            palette.background.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header
                    letterCard
                        .padding(.top, 18)
                    actions
                        .padding(.top, 26)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
        }
        .confirmationDialog(l.reportTitle, isPresented: $showReportDialog, titleVisibility: .visible) {
            Button(l.reportAbuse) { Task { await report(reason: "abuse") } }
            Button(l.reportSpam) { Task { await report(reason: "spam") } }
            Button(l.reportOther) { Task { await report(reason: "other") } }
            Button(l.cancel, role: .cancel) {}
        }
        .confirmationDialog(l.blockTitle, isPresented: $showBlockDialog, titleVisibility: .visible) {
            Button(l.blockConfirm, role: .destructive) { Task { await block() } }
            Button(l.cancel, role: .cancel) {}
        } message: {
            Text(l.blockBody)
        }
        .alert(alertText ?? "", isPresented: $showAlert) {
            Button(l.done, role: .cancel) {}
        }
        .onAppear { thanked = gift.thanked }
        .sheet(item: $shareImage) { item in
            ActivitySheet(items: [item.image])
                .presentationDetents([.medium, .large])
        }
    }

    private var header: some View {
        HStack {
            WaxSeal(palette: palette, size: 34, design: gift.design)
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(palette.textSecondary)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(palette.surface))
                    .overlay(Circle().strokeBorder(palette.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(l.close)
        }
        .padding(.top, 14)
    }

    private var letterCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                CategoryChip(palette: palette, title: l.categoryName(gift.category), onPaper: true)
                Spacer()
                Image(systemName: dc.stampIcon)
                    .font(.system(size: 13))
                    .foregroundStyle(dc.stampInkColor.opacity(0.65))
            }

            Text(l.letterGreeting)
                .font(.display(19, weight: .medium))
                .foregroundStyle(dc.inkSoftColor)
                .padding(.top, 24)

            Text(gift.body)
                .font(.display(24, weight: .medium))
                .foregroundStyle(dc.inkColor)
                .lineSpacing(9)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
                .textSelection(.enabled)

            Text(l.fromStranger)
                .font(.display(16, weight: .medium))
                .foregroundStyle(dc.inkSoftColor)
                .padding(.top, 22)

            GoldDivider(palette: palette, width: 104)
                .frame(maxWidth: .infinity)
                .padding(.top, 26)

            if outcome == nil {
                HStack(spacing: 10) {
                    ThankButton(palette: palette, thanked: thanked, onPaper: true) {
                        Task { await thank() }
                    }
                    Spacer(minLength: 0)
                    Button {
                        share()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 15, weight: .semibold))
                            Text(l.shareGift)
                                .font(.ui(15, weight: .semibold))
                        }
                        .foregroundStyle(palette.inkSoft)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(Capsule().fill(palette.stampPink.opacity(0.14)))
                        .overlay(Capsule().strokeBorder(palette.hairline, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 18)
            }

            moderationRow
                .padding(.top, 14)
        }
        .padding(26)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(dc.letterColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(palette.goldFaint.opacity(0.6), lineWidth: 1)
        )
        .shadow(color: .black.opacity(palette.isDark ? 0.45 : 0.14), radius: 22, y: 12)
    }

    @ViewBuilder
    private var moderationRow: some View {
        if let outcome {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "checkmark.seal")
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(palette.stampInk)
                VStack(alignment: .leading, spacing: 3) {
                    Text(outcome == .reported ? l.reportThanksTitle : l.blockThanksTitle)
                        .font(.display(16, weight: .semibold))
                        .foregroundStyle(palette.ink)
                    Text(outcome == .reported ? l.reportThanksBody : l.blockThanksBody)
                        .font(.ui(14))
                        .foregroundStyle(palette.inkSoft)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
        } else {
            HStack(spacing: 22) {
                Button {
                    showReportDialog = true
                } label: {
                    Label(l.report, systemImage: "flag")
                        .font(.ui(14.5, weight: .semibold))
                        .foregroundStyle(palette.inkSoft)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Button {
                    showBlockDialog = true
                } label: {
                    Label(l.blockSender, systemImage: "eye.slash")
                        .font(.ui(14.5, weight: .semibold))
                        .foregroundStyle(palette.stampInk)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if isWorking {
                    ProgressView()
                        .tint(palette.stampInk)
                }
                Spacer(minLength: 0)
            }
            .disabled(isWorking)
        }
    }

    @ViewBuilder
    private var actions: some View {
        if !state.canSend {
            SecondaryButton(palette: palette, title: l.done) { dismiss() }
        } else {
            VStack(spacing: 12) {
                PrimaryButton(palette: palette, title: l.nowLeaveYours, systemImage: "pencil.line") {
                    onLeaveGift()
                }
                Button(l.done) { dismiss() }
                    .font(.ui(15.5, weight: .semibold))
                    .foregroundStyle(palette.textSecondary)
                    .buttonStyle(.plain)
                    .padding(.top, 2)
            }
        }
    }

    private func thank() async {
        guard !thanked else { return }
        withAnimation(.easeInOut(duration: 0.3)) { thanked = true }
        Haptics.letterArrived()
        do {
            try await state.thank(gift: gift)
        } catch {
            // Keep the filled heart locally; the collection already saved it
            // and a repeat thank is idempotent on the server.
            CollectionStore.shared.markThanked(gift.id)
        }
    }

    @MainActor
    private func share() {
        if let image = ShareCardRenderer.render(gift: gift, l: l) {
            shareImage = ShareImageItem(image: image)
        }
    }

    private func report(reason: String) async {
        isWorking = true
        do {
            try await state.report(gift: gift, reason: reason)
            withAnimation(.easeInOut(duration: 0.3)) { outcome = .reported }
        } catch {
            alertText = l.genericError
            showAlert = true
        }
        isWorking = false
    }

    private func block() async {
        isWorking = true
        do {
            try await state.block(gift: gift)
            withAnimation(.easeInOut(duration: 0.3)) { outcome = .blocked }
            Haptics.letterArrived()
        } catch {
            alertText = l.genericError
            showAlert = true
        }
        isWorking = false
    }
}
