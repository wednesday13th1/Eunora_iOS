import SwiftUI
import CoreText

// Values from src/index.css and App.tsx at the revision in docs/WEB_SYNC.md.
enum EunoraTheme {
    // index.css .scroll-modal-wrap / App.tsx LetterShelf / Extras.tsx InfoModal.
    static let letterBackdropBlur:CGFloat=12
    static let dialogBackdropBlur:CGFloat=6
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
    static let helplineColors:[UInt32]=[0x7A9AB0,0x6A8A9A,0x8A7A9A,0x8A8A7A,0x9A8070,0x6A8A78]
    static func questColor(_ id:String)->Color {
        Color(hex:["anchor":0x7A9AB0,"wave":0x6A8A9A,"crew":0x8A7A9A,"nourish":0x6A8A78,"harbor":0x7A86A8,"treasure":0xA08A5A][id] ?? 0x7A9AB0)
    }
    static func rank(_ xp:Int)->(name:String,asset:String) {
        if xp < 1000 { return ("Deckhand","Bucket") }
        if xp < 2200 { return ("First Mate","Compass") }
        if xp < 4000 { return ("Navigator","Wheel") }
        return ("Captain","Hat")
    }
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
        case .light,.thin,.ultraLight: "QuicksandLight-Light"
        default: "Quicksand-Regular"
        }
        return .custom(name, size: size, relativeTo: .body)
    }
    static func display(_ size: CGFloat = 30, italic: Bool = false) -> Font {
        .custom(italic ? "PlayfairDisplay-Italic" : "PlayfairDisplay-Regular", size: size, relativeTo: .title)
    }
    private static let registeredFonts:Void = {
        for url in Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [] {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }()
    static func registerFonts() { _ = registeredFonts }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, opacity: 1)
    }
}

struct WebButtonStyle: ButtonStyle {
    var secondary=false
    var size:CGFloat=14
    var horizontal:CGFloat=24
    var vertical:CGFloat=12
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(EunoraTheme.body(size,weight:.bold)).foregroundStyle(secondary ? EunoraTheme.navy : .white)
            .frame(minHeight:size*1.5).padding(.horizontal,horizontal).padding(.vertical,vertical)
            .background {
                if secondary { Capsule().fill(.white.opacity(0.7)).overlay(Capsule().stroke(EunoraTheme.deep.opacity(0.45),lineWidth:1.5)) }
                else { WebPrimaryGradient().clipShape(Capsule()) }
            }
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.95 : 1)
            .shadow(color:EunoraTheme.navy.opacity(configuration.isPressed ? 0.12 : 0),radius:3,y:2)
            .animation(reduceMotion ? nil : .timingCurve(0.34,1.56,0.64,1,duration:0.25),value:configuration.isPressed)
            .frame(minHeight:44)

    }
}

struct WebCard: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(25.5) // CSS padding 24px + the 1.5px border inside border-box.
            .background(.white.opacity(0.82), in: RoundedRectangle(cornerRadius: EunoraTheme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: EunoraTheme.cardRadius).strokeBorder(EunoraTheme.steel.opacity(0.2), lineWidth: 1.5))
            .shadow(color: EunoraTheme.navy.opacity(0.07), radius: 12, y: 4)
    }
}

struct SectionHeading: View {
    let eyebrow: String
    let title: String
    let emphasis: String
    let detail: String
    var eyebrowColor:UInt32=0x5A7A92
    var emphasisColor:UInt32=0x5A7A92
    var headingSize:CGFloat=30
    var body: some View {
        VStack(spacing:0) {
            WebText(eyebrow.uppercased(),size:12,lineHeight:18,bold:true,color:eyebrowColor,tracking:2.4,centered:true).padding(.bottom,14)
            WebText(runs:[WebTextRun(text:title),WebTextRun(text:" "),WebTextRun(text:emphasis,italic:true,color:emphasisColor)],size:headingSize,lineHeight:headingSize*1.2).modifier(WebHeadingMotion()).padding(.bottom,16)
            WebText(detail,size:16,lineHeight:27.2,color:0x6A8A98,centered:true)
        }.multilineTextAlignment(.center).frame(maxWidth: 500)
    }
}

extension EnvironmentValues {
    @Entry var eunoraMotionActive:Bool = true
    /// Deterministic animation clock for comparison captures; production leaves nil.
    @Entry var eunoraMotionTime:Double? = nil
    @Entry var eunoraRetainsPinnedInk:Bool = false
}

/// CSS 135deg follows a 45-degree direction even on a wide pill.
/// A topLeading-to-bottomTrailing unit gradient would change angle with aspect ratio.
struct WebPrimaryGradient:View {
    var body:some View {
        GeometryReader { geo in
            let w=max(1,geo.size.width),h=max(1,geo.size.height)
            LinearGradient(colors:[EunoraTheme.steel,Color(hex:0x7A9AB0)],startPoint:UnitPoint(x:(w-h)/(4*w),y:(h-w)/(4*h)),endPoint:UnitPoint(x:(3*w+h)/(4*w),y:(w+3*h)/(4*h)))
        }
    }
}
