import SwiftUI
import CoreText

// Values from src/index.css and App.tsx at the revision in docs/WEB_SYNC.md.
enum EunoraTheme {
    static let steel = Color(hex: 0x9AB3CA)
    static let sky = Color(hex: 0xC6DDED)
    static let foam = Color(hex: 0xDFEAEB)
    static let sand = Color(hex: 0xE0D8D0)
    static let navy = Color(hex: 0x2C4A5C)
    static let muted = Color(hex: 0x6A8A98)
    static let deep = Color(hex: 0x5A7A92)
    static let gold = Color(hex: 0xC49A42)
    static let parchment = Color(hex: 0xF8F0E4)
    static let parchmentDark = Color(hex: 0xEDDEC8)
    static let ink = Color(hex: 0x3A2A1A)
    static let pageInset: CGFloat = 24
    static let cardRadius: CGFloat = 20
    static let cardGap: CGFloat = 14
    static let sectionTop: CGFloat = 100
    static let sectionBottom: CGFloat = 130
    static let corkDuration = 0.65
    static let bottleDelay: UInt64 = 1_420_000_000
    static let unfurlDuration = 0.9
    static let primaryGradient = LinearGradient(colors: [steel, Color(hex: 0x7A9AB0)], startPoint: .topLeading, endPoint: .bottomTrailing)

    static func body(_ size: CGFloat = 16, weight: Font.Weight = .regular) -> Font {
        let name: String = switch weight {
        case .bold, .heavy, .black: "Quicksand-Bold"
        case .semibold: "Quicksand-SemiBold"
        case .medium: "Quicksand-Medium"
        default: "Quicksand-Regular"
        }
        return .custom(name, size: size, relativeTo: .body)
    }
    static func display(_ size: CGFloat = 30, italic: Bool = false) -> Font {
        .custom(italic ? "PlayfairDisplay-Italic" : "PlayfairDisplay-Regular", size: size, relativeTo: .title)
    }
    static func registerFonts() {
        for url in Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [] {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, opacity: 1)
    }
}

struct WebButtonStyle: ButtonStyle {
    var secondary = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(EunoraTheme.body(14, weight: .bold))
            .foregroundStyle(secondary ? EunoraTheme.navy : .white)
            .padding(.horizontal, 24).padding(.vertical, 12)
            .frame(minHeight: 44)
            .background {
                Capsule().fill(secondary ? AnyShapeStyle(.white.opacity(0.7)) : AnyShapeStyle(EunoraTheme.primaryGradient))
            }
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct WebCard: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(24)
            .background(.white.opacity(0.82), in: RoundedRectangle(cornerRadius: EunoraTheme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: EunoraTheme.cardRadius).stroke(EunoraTheme.steel.opacity(0.2), lineWidth: 1.5))
            .shadow(color: EunoraTheme.navy.opacity(0.07), radius: 12, y: 4)
    }
}

struct SectionHeading: View {
    let eyebrow: String
    let title: String
    let emphasis: String
    let detail: String
    var body: some View {
        VStack(spacing: 14) {
            Text(LocalizedStringKey(eyebrow)).textCase(.uppercase).font(EunoraTheme.body(12, weight: .bold)).tracking(2.4).foregroundStyle(EunoraTheme.deep)
            Text("\(Text(LocalizedStringKey(title)).foregroundStyle(EunoraTheme.navy)) \(Text(LocalizedStringKey(emphasis)).italic().foregroundStyle(EunoraTheme.deep))")
                .font(EunoraTheme.display()).lineSpacing(6).accessibilityAddTraits(.isHeader).modifier(WebHeadingMotion())
            Text(LocalizedStringKey(detail)).font(EunoraTheme.body()).foregroundStyle(EunoraTheme.muted).lineSpacing(7)
        }.multilineTextAlignment(.center).frame(maxWidth: 500)
    }
}

extension EnvironmentValues {
    @Entry var eunoraMotionActive:Bool = true
}
