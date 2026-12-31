import SwiftUI
#if canImport(UIKit)
import UIKit
struct SelectableWebText:UIViewRepresentable {
    let text:String
    var size:CGFloat=14.5
    var lineHeight:CGFloat=28.275
    var serif=true
    var color:UInt32=0x3A2A1A
    @Environment(\.locale) private var locale
    func makeUIView(context:Context)->UITextView {
        let view=UITextView();view.isEditable=false;view.isSelectable=true;view.isScrollEnabled=false
        view.backgroundColor = .clear;view.textContainerInset = .zero;view.textContainer.lineFragmentPadding=0
        return view
    }
    func updateUIView(_ view:UITextView,context:Context) {
        let bundle=Bundle.main.path(forResource:locale.language.languageCode?.identifier ?? "en",ofType:"lproj").flatMap(Bundle.init(path:)) ?? .main
        let metrics=UIFontMetrics(forTextStyle:.body),paragraph=NSMutableParagraphStyle()
        paragraph.minimumLineHeight=metrics.scaledValue(for:lineHeight);paragraph.maximumLineHeight=paragraph.minimumLineHeight
        let font=metrics.scaledFont(for:UIFont(name:serif ? "PlayfairDisplay-Regular" : "Quicksand-Regular",size:size) ?? .systemFont(ofSize:size))
        let value=NSAttributedString(string:bundle.localizedString(forKey:text,value:text,table:nil),attributes:[.font:font,.paragraphStyle:paragraph,.foregroundColor:UIColor(red:CGFloat((color>>16)&255)/255,green:CGFloat((color>>8)&255)/255,blue:CGFloat(color&255)/255,alpha:1)])
        if view.attributedText != value { view.attributedText=value }
    }
    func sizeThatFits(_ proposal:ProposedViewSize,uiView:UITextView,context:Context)->CGSize? {
        let width=proposal.width ?? 320
        return CGSize(width:width,height:uiView.sizeThatFits(CGSize(width:width,height:CGFloat.greatestFiniteMagnitude)).height)
    }
}
#else
struct SelectableWebText:View { let text:String;var size:CGFloat=14.5;var lineHeight:CGFloat=28.275;var serif=true;var color:UInt32=0x3A2A1A;var body:some View { Text(LocalizedStringKey(text)).textSelection(.enabled) } }
#endif
