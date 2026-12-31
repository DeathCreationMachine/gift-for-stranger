import SwiftUI

struct ComposeView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var ads: AdsManager
    @Environment(\.l10n) private var l
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var category: GiftCategory = .kind
    @State private var text: String = ""
    @State private var isSending = false
    @State private var justSent = false
    @State private var errorText: String?
    @State private var agreedCheckbox = false
    @State private var showTerms = false
    @State private var showShop = false
    @State private var adWorking = false
    @State private var alertText: String?
    @State private var showAlert = false
    @FocusState private var editorFocused: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var editorHeight: CGFloat {
        if dynamicTypeSize >= .accessibility1 { return 252 }
        if dynamicTypeSize > .large { return 208 }
        return 168
    }

    private var characterLimit: Int { store.isPlus ? 500 : 280 }
    private var palette: Palette { Palette(colorScheme) }

    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ZStack {
            palette.background.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header
                    content
                        .padding(.top, 22)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        // Send stays pinned above the keyboard instead of hiding under it.
        .safeAreaInset(edge: .bottom) {
            if settings.agreedToTerms && !justSent && state.canSend {
                PrimaryButton(
                    palette: palette,
                    title: isSending ? l.sending : l.sendGift,
                    systemImage: "paperplane",
                    isLoading: isSending,
                    isEnabled: trimmedText.count >= 3
                ) {
                    Task { await send() }
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 12)
                .background(palette.background.opacity(0.92))
            }
        }
        .alert(alertText ?? "", isPresented: $showAlert) {
            Button(l.done, role: .cancel) {}
        }
        .sheet(isPresented: $showShop) {
            ShopView()
                .environmentObject(store)
                .environmentObject(settings)
                .environment(\.l10n, l)
                .environment(\.layoutDirection, settings.lang.layoutDirection)
                .preferredColorScheme(settings.themePref.colorScheme)
        }
        .sheet(isPresented: $showTerms) {
            NavigationStack {
                LegalTextView(title: l.termsOfUse, text: l.termsText)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(l.done) { showTerms = false }
                                .font(.ui(16, weight: .semibold))
                        }
                    }
            }
                .environmentObject(settings)
                .environment(\.l10n, l)
                .environment(\.layoutDirection, settings.lang.layoutDirection)
                .preferredColorScheme(settings.themePref.colorScheme)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(l.done) { editorFocused = false }
                    .font(.ui(15, weight: .semibold))
            }
        }
    }

    private var header: some View {
        HStack {
            Text(l.composeTitle)
                .font(.display(23, weight: .semibold))
                .foregroundStyle(palette.textPrimary)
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
        .padding(.top, 16)
    }

    @ViewBuilder
    private var content: some View {
        if !settings.agreedToTerms {
            agreementGate
        } else if justSent && !state.canSend {
            confirmation(
                title: l.sentTitle,
                body: l.sentBody
            )
        } else if !state.canSend {
            VStack(spacing: 0) {
                confirmation(
                    title: l.alreadySentTitle,
                    body: l.alreadySentBody
                )
                if state.adSendsLeft > 0 && !store.isPlus {
                    PrimaryButton(palette: palette, title: l.extraSendAd,
                                  systemImage: "play.rectangle",
                                  isLoading: adWorking) {
                        watchAdForExtraSend()
                    }
                    .padding(.top, 18)
                }
            }
        } else {
            form
        }
    }

    // MARK: Agreement gate (required before the first send)

    private var agreementGate: some View {
        VStack(alignment: .leading, spacing: 0) {
            WaxSeal(palette: palette, size: 58)
                .frame(maxWidth: .infinity)
            Text(l.agreementTitle)
                .font(.display(24, weight: .semibold))
                .foregroundStyle(palette.textPrimary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 18)
            Text(l.agreementIntro)
                .font(.ui(15.5))
                .foregroundStyle(palette.textSecondary)
                .lineSpacing(5)
                .padding(.top, 10)

            VStack(alignment: .leading, spacing: 13) {
                ForEach(Array(l.agreementPoints.enumerated()), id: \.offset) { _, point in
                    HStack(alignment: .top, spacing: 11) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(palette.gold)
                            .padding(.top, 5)
                        Text(point)
                            .font(.ui(15))
                            .foregroundStyle(palette.textPrimary)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(palette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(palette.hairline, lineWidth: 1)
            )
            .padding(.top, 18)

            Button {
                agreedCheckbox.toggle()
                Haptics.gentleTap()
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: agreedCheckbox ? "checkmark.square.fill" : "square")
                        .font(.system(size: 23, weight: .regular))
                        .foregroundStyle(agreedCheckbox ? palette.burgundy : palette.textFaint)
                    Text(l.agreementCheckbox)
                        .font(.ui(15.5, weight: .medium))
                        .foregroundStyle(palette.textPrimary)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
            .accessibilityLabel(l.agreementCheckbox)
            .accessibilityAddTraits(agreedCheckbox ? [.isSelected] : [])
            .padding(.top, 20)

            PrimaryButton(palette: palette, title: l.agreementButton, isEnabled: agreedCheckbox) {
                settings.agreedToTerms = true
                Haptics.letterArrived()
            }
            .padding(.top, 22)

            Button(l.readFullTerms) { showTerms = true }
                .font(.ui(15, weight: .semibold))
                .foregroundStyle(palette.gold)
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .padding(.top, 16)
        }
    }

    // MARK: Form

    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            if justSent {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(palette.gold)
                    Text(l.sentTitle)
                        .font(.display(16.5, weight: .semibold))
                        .foregroundStyle(palette.textPrimary)
                }
                .padding(.bottom, 14)
            }
            Text(l.composeIntro)
                .font(.ui(15.5))
                .foregroundStyle(palette.textSecondary)
                .lineSpacing(5)

            LazyVGrid(
                columns: [GridItem(.flexible(), alignment: .leading),
                          GridItem(.flexible(), alignment: .leading)],
                alignment: .leading,
                spacing: 10
            ) {
                ForEach(GiftCategory.allCases) { item in
                    Button {
                        category = item
                        Haptics.gentleTap()
                    } label: {
                        CategoryChip(
                            palette: palette,
                            title: l.categoryName(item),
                            selected: category == item
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(l.categoryName(item))
                    .accessibilityAddTraits(category == item ? [.isSelected] : [])
                }
            }
            .padding(.top, 20)

            designPicker
                .padding(.top, 22)

            editor
                .padding(.top, 16)

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "heart")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palette.gold)
                    .padding(.top, 2)
                Text(l.guidelines)
                    .font(.ui(14))
                    .foregroundStyle(palette.textSecondary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.top, 14)

            if let errorText {
                Text(errorText)
                    .font(.ui(14.5, weight: .medium))
                    .foregroundStyle(palette.burgundy)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(palette.burgundySoft)
                    )
                    .padding(.top, 16)
                    .transition(.opacity)
            }

        }
        .animation(.easeInOut(duration: 0.25), value: errorText)
    }

    private var designPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(l.chooseDesign)
                .font(.ui(14.5, weight: .semibold))
                .foregroundStyle(palette.textSecondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(EnvelopeDesign.allCases) { design in
                        designOption(design)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private func designOption(_ design: EnvelopeDesign) -> some View {
        let owned = store.ownsDesign(design)
        let selected = store.effectiveDesign == design
        return Button {
            if owned {
                store.selectedDesign = design
                Haptics.gentleTap()
            } else {
                showShop = true
            }
        } label: {
            VStack(spacing: 7) {
                ZStack(alignment: .topTrailing) {
                    EnvelopeView(palette: palette, progress: .sealed, design: design)
                        .frame(width: 92)
                    if !owned {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(palette.onBurgundy)
                            .frame(width: 22, height: 22)
                            .background(Circle().fill(palette.burgundy))
                            .offset(x: 6, y: -6)
                    }
                }
                Text(l.designName(design))
                    .font(.ui(13, weight: selected ? .bold : .medium))
                    .foregroundStyle(selected ? palette.gold : palette.textSecondary)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(palette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(selected ? palette.gold : palette.hairline,
                                  lineWidth: selected ? 1.6 : 1)
            )
            .opacity(owned ? 1 : 0.75)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(l.designName(design))
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    private func watchAdForExtraSend() {
        guard !adWorking else { return }
        adWorking = true
        Task { @MainActor in
            guard await ads.prepareAndWait() else {
                adWorking = false
                alertText = l.adUnavailable
                showAlert = true
                return
            }
            showPreparedSendAd()
        }
    }

    private func showPreparedSendAd() {
        ads.showRewarded(placement: .extraSend) { rewarded in
            Task { @MainActor in
                if rewarded {
                    try? await state.adGrant(kind: "send")
                    Haptics.letterArrived()
                }
                adWorking = false
            }
        }
    }

    private var editor: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(palette.surface)
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(editorFocused ? palette.gold.opacity(0.7) : palette.hairline,
                              lineWidth: 1)

            if text.isEmpty {
                Text(l.composePlaceholder(category))
                    .font(.display(18, weight: .regular))
                    .foregroundStyle(palette.textFaint)
                    .padding(.horizontal, 18)
                    .padding(.top, 17)
                    .allowsHitTesting(false)
            }

            TextEditor(text: $text)
                .font(.display(19, weight: .regular))
                .foregroundStyle(palette.textPrimary)
                .scrollContentBackground(.hidden)
                .focused($editorFocused)
                .padding(.horizontal, 12)
                .padding(.top, 9)
                .padding(.bottom, 26)

            Text("\(l.number(text.count))/\(l.number(characterLimit))")
                .font(.ui(12.5, weight: .medium))
                .foregroundStyle(text.count >= characterLimit ? palette.burgundy : palette.textFaint)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.trailing, 14)
                .padding(.bottom, 10)
                .allowsHitTesting(false)
        }
        .frame(height: editorHeight)
        .onChange(of: text) { _, newValue in
            if newValue.count > characterLimit {
                text = String(newValue.prefix(characterLimit))
            }
            if errorText != nil { errorText = nil }
        }
    }

    // MARK: Confirmation

    private func confirmation(title: String, body: String) -> some View {
        VStack(spacing: 0) {
            WaxSeal(palette: palette, size: 72)
                .padding(.top, 26)
            Text(title)
                .font(.display(25, weight: .semibold))
                .foregroundStyle(palette.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.top, 22)
            Text(body)
                .font(.ui(15.5))
                .foregroundStyle(palette.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.top, 10)
                .padding(.horizontal, 8)
            PrimaryButton(palette: palette, title: l.done) { dismiss() }
                .padding(.top, 30)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Send

    private func send() async {
        guard !isSending else { return }
        isSending = true
        errorText = nil
        do {
            try await state.sendGift(category: category, body: trimmedText,
                                     design: store.effectiveDesign,
                                     ownedDesigns: store.ownedDesignIDs)
            editorFocused = false
            text = ""
            withAnimation(.easeInOut(duration: 0.35)) { justSent = true }
            Haptics.letterArrived()
        } catch APIError.moderation(let reason) {
            errorText = l.moderationMessage(reason: reason)
            Haptics.sealBreak()
        } catch APIError.alreadySent {
            // AppState already flipped sentToday; the confirmation shows.
            withAnimation(.easeInOut(duration: 0.35)) { justSent = false }
        } catch APIError.blocked {
            errorText = l.blockedSend
        } catch APIError.rateLimited {
            errorText = l.rateLimited
        } catch APIError.network {
            errorText = l.offlineBody
        } catch {
            errorText = l.genericError
        }
        isSending = false
    }
}
