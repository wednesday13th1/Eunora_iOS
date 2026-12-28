import SwiftUI

struct InformationDocument:Decodable {
    let title:String
    let intro:String?
    let items:[[String]]?
    let paragraphs:[String]?
    let team:String?
    let funding:String?
    static let documents:[String:InformationDocument] = BundleData.load("information")
}
struct InformationView:View {
    let kind:String
    let onClose:()->Void
    var body:some View {
        GeometryReader { geometry in
            ZStack {
                EunoraTheme.navy.opacity(0.55).ignoresSafeArea().onTapGesture(perform:onClose)
                if let document=InformationDocument.documents[kind] {
                    ScrollView {
                        VStack(alignment:.leading,spacing:14) {
                            HStack(alignment:.top) {
                                Text(LocalizedStringKey(document.title)).font(EunoraTheme.display(30)).accessibilityAddTraits(.isHeader)
                                Spacer(minLength:8)
                                Button("✕",action:onClose).frame(width:44,height:44).background(EunoraTheme.steel.opacity(0.25),in:Circle()).accessibilityLabel("Close information")
                            }
                            if let intro=document.intro { paragraph(intro) }
                            ForEach(document.paragraphs ?? [],id:\.self) { paragraph($0) }
                            ForEach(document.items ?? [],id:\.self) { item in
                                if item.count == 2 {
                                    VStack(alignment:.leading,spacing:4) { Text(LocalizedStringKey(item[0])).font(EunoraTheme.body(16,weight:.bold)); paragraph(item[1]) }
                                }
                            }
                            if let team=document.team { paragraph(team) }
                            if let funding=document.funding { paragraph(funding) }
                        }.padding(.horizontal,30).padding(.vertical,28)
                    }.frame(maxWidth:640,maxHeight:geometry.size.height*0.88)
                        .background(Color(hex:0xF8F3EE),in:RoundedRectangle(cornerRadius:24))
                        .shadow(color:Color(hex:0x14283C).opacity(0.4),radius:40,y:30).padding(16)
                }
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }.accessibilityAddTraits(.isModal)
    }
    private func paragraph(_ value:String)->some View { Text(LocalizedStringKey(value)).font(EunoraTheme.body(15)).lineSpacing(9).foregroundStyle(Color(hex:0x4A6A82)).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading) }
}
struct FamilyGuideView:View {
    private struct Guide:Decodable {
        struct Block:Decodable { let title:String; let items:[String] }
        let intro:String
        let blocks:[Block]
        let footer:String
        static let shared:Guide = BundleData.load("family")
    }
    var body:some View {
        VStack(alignment:.leading,spacing:16) {
            Text(LocalizedStringKey(Guide.shared.intro)).font(EunoraTheme.body(15)).lineSpacing(9).foregroundStyle(Color(hex:0x4A6A82))
            ForEach(Guide.shared.blocks,id:\.title) { block in
                VStack(alignment:.leading,spacing:10) {
                    Text(LocalizedStringKey(block.title)).font(EunoraTheme.body(16,weight:.bold))
                    ForEach(block.items,id:\.self) { item in HStack(alignment:.top,spacing:8) { Text("•"); Text(LocalizedStringKey(item)) }.font(EunoraTheme.body(14)).lineSpacing(10.5).foregroundStyle(Color(hex:0x4A6A82)) }
                }.padding(.horizontal,22).padding(.vertical,20).frame(maxWidth:.infinity,alignment:.leading)
                    .background(.white.opacity(0.75),in:RoundedRectangle(cornerRadius:20)).overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.steel.opacity(0.3),lineWidth:1.5))
            }
            Text(LocalizedStringKey(Guide.shared.footer)).font(EunoraTheme.body(13)).lineSpacing(9).foregroundStyle(EunoraTheme.muted)
        }
    }
}
