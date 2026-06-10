import SwiftUI

/// Central design tokens for the "Table for 2" premium dark aesthetic:
/// near-black plum canvas, champagne-gold primary accent, royal-purple secondary.
enum T42 {

    // MARK: - Palette

    static let background    = Color(hex: 0x0D0A13)   // near-black plum
    static let surface       = Color(hex: 0x191322)   // default card
    static let surfaceRaised = Color(hex: 0x231A31)   // elevated card / input
    static let stroke        = Color(hex: 0x352947)   // hairline borders

    static let gold       = Color(hex: 0xDCB85E)      // primary CTA / highlights
    static let goldDeep   = Color(hex: 0xA8842F)
    static let purple     = Color(hex: 0x9B6CFF)      // secondary accent
    static let purpleDeep = Color(hex: 0x5B2DB3)

    static let textPrimary   = Color(hex: 0xF6F1E7)   // warm ivory
    static let textSecondary = Color(hex: 0xA79DB8)
    static let onGold  = Color(hex: 0x1A1206)         // text placed on gold fills
    static let danger  = Color(hex: 0xE5484D)
    static let success = Color(hex: 0x3FBF8F)

    // MARK: - Gradients

    static let goldGradient = LinearGradient(
        colors: [gold, goldDeep],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    static let purpleGradient = LinearGradient(
        colors: [purple, purpleDeep],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    static let sceneGradient = LinearGradient(
        colors: [Color(hex: 0x161021), background],
        startPoint: .top, endPoint: .bottom)

    // MARK: - Typography

    static func display(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red:   Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8)  & 0xFF) / 255,
                  blue:  Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

// MARK: - Reusable styling

struct T42CardModifier: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(T42.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(T42.stroke, lineWidth: 1)))
    }
}

extension View {
    func t42Card(padding: CGFloat = 16) -> some View {
        modifier(T42CardModifier(padding: padding))
    }

    func t42Screen() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(T42.sceneGradient.ignoresSafeArea())
    }
}

struct T42PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(T42.onGold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(T42.goldGradient, in: Capsule())
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct T42GhostButtonStyle: ButtonStyle {
    var tint: Color = T42.purple
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Capsule().stroke(tint.opacity(0.6), lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
