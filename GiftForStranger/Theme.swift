import SwiftUI
import UIKit

// MARK: - Preferences

enum Lang: String {
    case ar
    case en

    var layoutDirection: LayoutDirection {
        self == .ar ? .rightToLeft : .leftToRight
    }
}

enum LanguagePref: String, CaseIterable, Identifiable {
    case system
    case arabic
    case english

    var id: String { rawValue }

    var resolved: Lang {
        switch self {
        case .arabic: return .ar
        case .english: return .en
        case .system:
            let preferred = Locale.preferredLanguages.first ?? "ar"
            return preferred.hasPrefix("ar") ? .ar : .en
        }
    }
}

enum ThemePref: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Palette
//
// v6 approved look: warm cream-to-blush, pink primary, teal accent.
// Dark keeps the same pink/teal identity on deep plum. The envelope and letter stay
// cream in both, like real paper under different light.

struct Palette {
    let isDark: Bool

    init(_ scheme: ColorScheme) {
        isDark = scheme == .dark
    }

    private func c(_ dark: UInt32, _ light: UInt32) -> Color {
        Color(hex: isDark ? dark : light)
    }

    var background: Color { c(0x20141E, 0xFFF7EE) }
    var backgroundDeep: Color { c(0x170E18, 0xFFE9E4) }
    var surface: Color { c(0x2C1D2A, 0xFFFFFF) }
    var surfaceRaised: Color { c(0x372638, 0xFFFDFB) }
    var hairline: Color { c(0x4A3348, 0xF3D9D7) }

    var textPrimary: Color { c(0xFFF3EC, 0x34233A) }
    var textSecondary: Color { c(0xD8BFCB, 0x7A6472) }
    var textFaint: Color { c(0xC4A8B8, 0x8A7280) }

    var burgundy: Color { c(0xFF4D7E, 0xFF4D7E) }
    var burgundyPressed: Color { c(0xE83A6B, 0xE83A6B) }
    var burgundySoft: Color { c(0x472233, 0xFFE3EC) }
    var onBurgundy: Color { Color.white }

    var gold: Color { c(0x2EC4B6, 0x0E9590) }
    var goldFaint: Color { c(0x1E7A78, 0x9ADCD6) }

    // Paper — constant in both themes, nudged deeper on cream so it reads.
    var envelope: Color { c(0xFFE3EC, 0xFFE3EC) }
    var envelopeFlap: Color { c(0xFFD3E2, 0xFFD3E2) }
    var envelopeFold: Color { c(0xFFC2D6, 0xFFC2D6) }
    var envelopeFoldDeep: Color { c(0xF7A8C4, 0xF7A8C4) }
    var envelopeInterior: Color { c(0xC9B184, 0xC3A97C) }
    var letter: Color { Color(hex: 0xFBF4E2) }
    var ink: Color { Color(hex: 0x2E2318) }
    var inkSoft: Color { Color(hex: 0x6E5B43) }
    var stampPink: Color { Color(hex: 0xE3A7AC) }
    var stampInk: Color { Color(hex: 0x8E2F3C) }
    var seal: Color { Color(hex: 0xFF4D7E) }
    var sealDeep: Color { Color(hex: 0xD92F63) }
    var sealMark: Color { Color.white }
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Typography
//
// Serif display for headlines and the letter itself (the system serif design
// carries Arabic well on iOS); plain system sans for interface text.

extension Font {
    /// Serif display that still honours Dynamic Type: the point size is the
    /// size at the default text setting, scaled by the user's preference.
    static func display(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        scaled(size: size, weight: weight, design: .rounded)
    }

    static func ui(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        scaled(size: size, weight: weight, design: .rounded)
    }

    private static func scaled(size: CGFloat, weight: Font.Weight,
                               design: UIFontDescriptor.SystemDesign) -> Font {
        let base = UIFont.systemFont(ofSize: size, weight: weight.uiWeight)
        let descriptor = base.fontDescriptor.withDesign(design) ?? base.fontDescriptor
        let font = UIFont(descriptor: descriptor, size: size)
        // Cap growth so the envelope ceremony and buttons keep their shape
        // at accessibility sizes while text still grows substantially.
        let metrics = UIFontMetrics(forTextStyle: .body)
        return Font(metrics.scaledFont(for: font, maximumPointSize: size * 1.6))
    }
}

extension Font.Weight {
    var uiWeight: UIFont.Weight {
        switch self {
        case .ultraLight: return .ultraLight
        case .thin: return .thin
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        default: return .regular
        }
    }
}

// MARK: - Shared components

/// Thin gold rule with a small diamond at its centre.
struct GoldDivider: View {
    let palette: Palette
    var width: CGFloat = 148

    var body: some View {
        HStack(spacing: 10) {
            rule
            Rectangle()
                .fill(palette.gold)
                .frame(width: 6, height: 6)
                .rotationEffect(.degrees(45))
            rule
        }
        .frame(width: width)
        .accessibilityHidden(true)
    }

    private var rule: some View {
        Rectangle()
            .fill(palette.gold.opacity(0.65))
            .frame(height: 1)
    }
}

struct PrimaryButton: View {
    let palette: Palette
    let title: String
    var systemImage: String? = nil
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .tint(palette.onBurgundy)
                } else if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(.display(19, weight: .semibold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(palette.onBurgundy)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 56)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(palette.burgundy)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(palette.gold.opacity(0.35), lineWidth: 1)
            )
            .shadow(color: palette.burgundy.opacity(0.28), radius: 14, y: 6)
            .opacity(isEnabled ? 1 : 0.45)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
    }
}

struct SecondaryButton: View {
    let palette: Palette
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(.display(17, weight: .semibold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(palette.textPrimary)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(palette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(palette.gold.opacity(0.55), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

/// Small category label, e.g. on the letter and in the composer.
struct CategoryChip: View {
    let palette: Palette
    let title: String
    var selected: Bool = false
    var onPaper: Bool = false

    var body: some View {
        Text(title)
            .font(.ui(13.5, weight: .semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .frame(minHeight: 32)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(border, lineWidth: 1)
            )
    }

    private var foreground: Color {
        if selected { return palette.onBurgundy }
        if onPaper { return palette.stampInk }
        return palette.textPrimary
    }

    private var background: Color {
        if selected { return palette.burgundy }
        if onPaper { return palette.stampPink.opacity(0.28) }
        return palette.surface
    }

    private var border: Color {
        if selected { return palette.burgundy }
        if onPaper { return palette.stampInk.opacity(0.35) }
        return palette.hairline
    }
}
