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
                            WebText(document.title,size:30,lineHeight:45,serif:true,heading:true).padding(.bottom,2)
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
                    }.scrollEdgeEffectHidden().frame(maxWidth:640,maxHeight:geometry.size.height*0.88)
                        .background(Color(hex:0xF8F3EE),in:RoundedRectangle(cornerRadius:24))
                        .overlay(alignment:.topTrailing) { Button(action:onClose) { Text("✕").font(.system(size:17)).foregroundStyle(Color(hex:0x3A5A72)).frame(width:34,height:34).background(EunoraTheme.steel.opacity(0.25),in:Circle()).frame(width:44,height:44) }.padding(.top,9).padding(.trailing,11).accessibilityLabel("Close information") }
                        .shadow(color:Color(hex:0x14283C).opacity(0.4),radius:40,y:30).padding(16)
                }
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }.accessibilityAddTraits(.isModal)
    }
    private func paragraph(_ value:String)->some View { SelectableWebText(text:value,size:15,lineHeight:26.25,serif:false,color:0x4A6A82).frame(maxWidth:.infinity,alignment:.leading) }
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
            WebText(Guide.shared.intro,size:15,lineHeight:26.25,color:0x4A6A82)
            ForEach(Guide.shared.blocks,id:\.title) { block in
                VStack(alignment:.leading,spacing:10) {
                    Text(LocalizedStringKey(block.title)).font(EunoraTheme.body(16,weight:.bold))
                    ForEach(block.items,id:\.self) { item in HStack(alignment:.top,spacing:8) { Text("•"); WebText(item,size:14,lineHeight:24.5,color:0x4A6A82) }.font(EunoraTheme.body(14)).foregroundStyle(Color(hex:0x4A6A82)) }
                }.padding(.horizontal,22).padding(.vertical,20).frame(maxWidth:.infinity,alignment:.leading)
                    .background(.white.opacity(0.75),in:RoundedRectangle(cornerRadius:20)).overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.steel.opacity(0.3),lineWidth:1.5))
            }
            WebText(Guide.shared.footer,size:13,lineHeight:22.1,color:0x6A8A98)
        }
    }
}
