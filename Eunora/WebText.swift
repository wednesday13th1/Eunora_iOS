import SwiftUI
#if canImport(UIKit)
import UIKit
import CoreText

struct WebTextRun:Equatable {
    var text:String
    var italic=false
    var color:UInt32=0x2C4A5C
    var opacity:CGFloat=1
}

/// CSS line boxes, rather than SwiftUI's font-leading plus lineSpacing.
/// Core Text keeps the source glyph advances and mixed roman/italic runs.
struct WebText:View {
    private let renderer:WebTextRenderer
    @State private var visible=true
    @Environment(\.eunoraRetainsPinnedInk) private var retainedByPinning
    init(_ text:String,size:CGFloat=16,lineHeight:CGFloat=27.2,serif:Bool=false,bold:Bool=false,color:UInt32=0x2C4A5C,opacity:CGFloat=1,tracking:CGFloat=0,centered:Bool=false,heading:Bool=false) {
        renderer=WebTextRenderer(text,size:size,lineHeight:lineHeight,serif:serif,bold:bold,color:color,opacity:opacity,tracking:tracking,centered:centered,heading:heading)
    }
    init(runs:[WebTextRun],size:CGFloat,lineHeight:CGFloat,serif:Bool=true,centered:Bool=true,heading:Bool=true) {
        renderer=WebTextRenderer(runs:runs,size:size,lineHeight:lineHeight,serif:serif,centered:centered,heading:heading)
    }
    var body:some View {
        var view=renderer;view.inkVisible=visible || retainedByPinning
        return view.onScrollVisibilityChange(threshold:0.01) { value in
            // Cache residency is bookkeeping, not part of a surrounding reveal.
            var transaction=Transaction(animation:nil);transaction.disablesAnimations=true
            withTransaction(transaction) { visible=value }
        }
    }
}
private struct WebTextRenderer:UIViewRepresentable {
    let runs:[WebTextRun]
    var size:CGFloat=16
    var lineHeight:CGFloat=27.2
    var serif=false
    var bold=false
    var tracking:CGFloat=0
    var centered=false
    var heading=false
    var inkVisible=true
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ text:String,size:CGFloat=16,lineHeight:CGFloat=27.2,serif:Bool=false,bold:Bool=false,color:UInt32=0x2C4A5C,opacity:CGFloat=1,tracking:CGFloat=0,centered:Bool=false,heading:Bool=false) {
        self.runs=[WebTextRun(text:text,color:color,opacity:opacity)]
        self.size=size;self.lineHeight=lineHeight;self.serif=serif;self.bold=bold;self.tracking=tracking;self.centered=centered;self.heading=heading
    }
    init(runs:[WebTextRun],size:CGFloat,lineHeight:CGFloat,serif:Bool=true,centered:Bool=true,heading:Bool=true) {
        self.runs=runs;self.size=size;self.lineHeight=lineHeight;self.serif=serif;self.centered=centered;self.heading=heading
    }
    func makeUIView(context:Context)->WebTextCanvas {
        let view=WebTextCanvas()
        view.setContentHuggingPriority(.required,for:.vertical)
        view.setContentCompressionResistancePriority(.required,for:.vertical)
        return view
    }
    func updateUIView(_ view:WebTextCanvas,context:Context) {
        view.setInkVisible(inkVisible)
        let code=locale.language.languageCode?.identifier ?? "en"
        let key=WebTextRenderKey(runs:runs,size:size,lineHeight:lineHeight,serif:serif,bold:bold,tracking:tracking,centered:centered,heading:heading,locale:code,category:view.traitCollection.preferredContentSizeCategory.rawValue,dynamicType:String(describing:typeSize))
        guard view.renderKey != key else {return}
        view.renderKey=key
        let bundle=Bundle.main.path(forResource:code,ofType:"lproj").flatMap(Bundle.init(path:)) ?? .main
        let metrics=UIFontMetrics(forTextStyle:heading ? .title1 : .body)
        let scale=metrics.scaledValue(for:1,compatibleWith:view.traitCollection)
        let text=NSMutableAttributedString()
        for run in runs {
            let name=serif ? (run.italic ? "PlayfairDisplay-Italic" : bold ? "PlayfairDisplay-SemiBold" : "PlayfairDisplay-Regular") : (bold ? "Quicksand-Bold" : "Quicksand-Regular")
            let base=UIFont(name:name,size:size*scale) ?? UIFont.systemFont(ofSize:size*scale)
            let font = !serif && run.italic ? UIFont(descriptor:base.fontDescriptor.withMatrix(CGAffineTransform(a:1,b:0,c:0.2,d:1,tx:0,ty:0)),size:size*scale) : base
            let color=UIColor(red:CGFloat((run.color>>16)&255)/255,green:CGFloat((run.color>>8)&255)/255,blue:CGFloat(run.color&255)/255,alpha:run.opacity)
            let trimmed=run.text.trimmingCharacters(in:.whitespacesAndNewlines)
            let translated=bundle.localizedString(forKey:trimmed,value:trimmed,table:nil)
            let localized:String
            if trimmed.isEmpty { localized=run.text }
            else if let range=run.text.range(of:trimmed) { localized=String(run.text[..<range.lowerBound])+translated+String(run.text[range.upperBound...]) }
            else { localized=translated }
            text.append(NSAttributedString(string:localized,attributes:[.font:font,.foregroundColor:color,.kern:tracking*scale,NSAttributedString.Key(kCTLanguageAttributeName as String):code]))
        }
        view.configure(text:text,lineHeight:lineHeight*scale,centered:centered,heading:heading)
    }
    func sizeThatFits(_ proposal:ProposedViewSize,uiView:WebTextCanvas,context:Context)->CGSize? {
        guard let width=proposal.width,width > 0,width.isFinite else { return nil }
        if proposal.height == 0 { return CGSize(width:width,height:0) }
        return CGSize(width:width,height:uiView.textHeight(width:width))
    }
}

fileprivate struct WebTextRenderKey:Equatable {
    let runs:[WebTextRun]
    let size:CGFloat,lineHeight:CGFloat
    let serif:Bool,bold:Bool
    let tracking:CGFloat
    let centered:Bool,heading:Bool
    let locale:String,category:String,dynamicType:String
}
final class WebTextCanvas:UIView {
    fileprivate var renderKey:WebTextRenderKey?
    private let ink=WebTextInkSurface()
    private var text=NSAttributedString()
    private var lineHeight:CGFloat=27.2
    private var centered=false
    private var heading=false
    private var typesetter:CTTypesetter?
    private var cachedWidth:CGFloat = -1
    private var cachedLines:[CTLine]=[]
    override init(frame:CGRect) {
        super.init(frame:frame);backgroundColor = .clear;isOpaque=false;isAccessibilityElement=true
        ink.owner=self;addSubview(ink)
    }
    required init?(coder:NSCoder) { fatalError("init(coder:) has not been implemented") }
    func setInkVisible(_ visible:Bool) {
        let hidden = !visible
        guard ink.isHidden != hidden else {return}
        CATransaction.begin();CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        ink.isHidden=hidden
        if visible {ink.setNeedsDisplay()}
        else {ink.layer.contents=nil}
    }
    func configure(text:NSAttributedString,lineHeight:CGFloat,centered:Bool,heading:Bool) {
        guard !self.text.isEqual(to:text) || self.lineHeight != lineHeight || self.centered != centered || self.heading != heading else { return }
        self.text=text;self.lineHeight=lineHeight;self.centered=centered;self.heading=heading
        typesetter=CTTypesetterCreateWithAttributedString(text);cachedWidth = -1
        accessibilityLabel=text.string;accessibilityTraits=heading ? [.staticText,.header] : .staticText
        invalidateIntrinsicContentSize();ink.setNeedsDisplay()
    }
    private func lines(width:CGFloat)->[CTLine] {
        guard cachedWidth != width else { return cachedLines }
        cachedWidth=width;cachedLines=[]
        guard let typesetter else { return [] }
        var index=0
        while index < text.length {
            let count=max(1,CTTypesetterSuggestLineBreak(typesetter,index,Double(width)))
            cachedLines.append(CTTypesetterCreateLine(typesetter,CFRange(location:index,length:min(count,text.length-index))))
            index += count
        }
        return cachedLines
    }
    func textHeight(width:CGFloat)->CGFloat { CGFloat(lines(width:width).count)*lineHeight }
    override func layoutSubviews() {
        super.layoutSubviews()
        // CSS overflow:visible lets italic descenders exceed a tight line box.
        // Keep layout/accessibility at the measured size and expand only the ink surface.
        let frame=bounds.insetBy(dx:-16,dy:-16)
        if ink.frame != frame { ink.frame=frame;ink.setNeedsDisplay() }
    }
    fileprivate func drawText(in context:CGContext) {
        context.translateBy(x:16,y:16)
        context.textMatrix = .identity;context.translateBy(x:0,y:bounds.height);context.scaleBy(x:1,y:-1)
        for (index,line) in lines(width:bounds.width).enumerated() {
            var ascent:CGFloat=0,descent:CGFloat=0,leading:CGFloat=0
            let advance=CGFloat(CTLineGetTypographicBounds(line,&ascent,&descent,&leading))-CGFloat(CTLineGetTrailingWhitespaceWidth(line))
            let baseline=CGFloat(index)*lineHeight+(lineHeight-ascent-descent)/2+ascent
            context.textPosition=CGPoint(x:centered ? (bounds.width-advance)/2 : 0,y:bounds.height-baseline)
            CTLineDraw(line,context)
        }
    }
}
private final class WebTextInkSurface:UIView {
    weak var owner:WebTextCanvas?
    init() { super.init(frame:.zero);backgroundColor = .clear;isOpaque=false;isUserInteractionEnabled=false;isAccessibilityElement=false;contentMode = .redraw }
    required init?(coder:NSCoder) { fatalError("init(coder:) has not been implemented") }
    override func draw(_ rect:CGRect) { if let context=UIGraphicsGetCurrentContext() { owner?.drawText(in:context) } }
}
#else
struct WebTextRun { var text:String;var italic=false;var color:UInt32=0x2C4A5C;var opacity:CGFloat=1 }
struct WebText:View {
    var text:String
    init(_ text:String,size:CGFloat=16,lineHeight:CGFloat=27.2,serif:Bool=false,bold:Bool=false,color:UInt32=0x2C4A5C,opacity:CGFloat=1,tracking:CGFloat=0,centered:Bool=false,heading:Bool=false){self.text=text}
    init(runs:[WebTextRun],size:CGFloat,lineHeight:CGFloat,serif:Bool=true,centered:Bool=true,heading:Bool=true){text=runs.map(\.text).joined()}
    var body:some View { Text(LocalizedStringKey(text)) }
}
#endif
