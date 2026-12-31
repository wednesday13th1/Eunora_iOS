import SwiftUI

struct LetterShelfView:View {
    let store:LetterStore
    let onOpen:(WebLetter)->Void
    let onClose:()->Void
    @State private var query=""
    @State private var count=24
    @State private var filtered:[WebLetter]=[]
    @State private var previews:[Int:String]=[:]
    @Environment(\.locale) private var locale
    var body:some View {
        GeometryReader { geometry in
            ZStack {
                EunoraTheme.navy.opacity(0.55).ignoresSafeArea().onTapGesture(perform:onClose)
                VStack(spacing:0) {
                    VStack(alignment:.leading,spacing:12) {
                        HStack {
                            Text("All letters").font(EunoraTheme.display(24)).accessibilityAddTraits(.isHeader)
                            Text("(\(store.letters.count))").font(EunoraTheme.body(15)).foregroundStyle(EunoraTheme.muted)
                            Spacer()
                            Button("✕",action:onClose).frame(width:44,height:44).background(EunoraTheme.steel.opacity(0.25),in:Circle()).accessibilityLabel("Close letters")
                        }
                        TextField("Search letters",text:$query).font(EunoraTheme.body(14)).padding(.horizontal,16).frame(minHeight:44)
                            .background(.white,in:Capsule()).overlay(Capsule().stroke(EunoraTheme.steel.opacity(0.5),lineWidth:1.5)).autocorrectionDisabled().accessibilityIdentifier("letter-search")
                    }.padding(.horizontal,22).padding(.vertical,18)
                    Divider().overlay(EunoraTheme.steel.opacity(0.3))
                    ScrollView {
                        LazyVGrid(columns:[GridItem(.adaptive(minimum:220),spacing:12)],spacing:12) {
                            ForEach(filtered.prefix(count)) { letter in
                                Button { onOpen(letter) } label: {
                                    HStack(alignment:.top,spacing:12) {
                                        RoundedRectangle(cornerRadius:6).fill(tint(letter.glassColor)).frame(width:14,height:34).padding(.top,2)
                                        VStack(alignment:.leading,spacing:3) {
                                            Text(letter.name).font(EunoraTheme.body(14,weight:.bold))
                                            Text(previews[letter.id] ?? letter.preview).font(EunoraTheme.body(12.5)).lineSpacing(6).foregroundStyle(EunoraTheme.muted)
                                        }.frame(maxWidth:.infinity,alignment:.leading)
                                    }.padding(.horizontal,16).padding(.vertical,14).frame(maxWidth:.infinity,alignment:.leading)
                                        .background(.white,in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(EunoraTheme.steel.opacity(0.3),lineWidth:1.5))
                                }.buttonStyle(.plain).accessibilityLabel("Open letter from \(letter.name)")
                            }
                        }
                        if filtered.isEmpty { Text("No letters match.").font(EunoraTheme.body(14)).foregroundStyle(EunoraTheme.muted).padding(30) }
                        if filtered.count > count { Button("Show more") { count += 24 }.buttonStyle(WebButtonStyle(secondary:true)).padding(.top,18) }
                    }.scrollEdgeEffectHidden().padding(22)
                }.frame(maxWidth:960,maxHeight:geometry.size.height*0.88)
                    .background(Color(hex:0xF8F3EE),in:RoundedRectangle(cornerRadius:24))
                    .shadow(color:Color(hex:0x14283C).opacity(0.4),radius:40,y:30).padding(16)
            }
        }.accessibilityAddTraits(.isModal)
            .onAppear(perform:filter)
            .onChange(of:query) { _,_ in count=24; filter() }
            .onChange(of:store.revision) { _,_ in filter() }
            .onChange(of:locale.identifier) { _,_ in filter() }
    }
    private func filter() {
        let code=locale.language.languageCode?.identifier ?? "en"
        let bundle=Bundle.main.path(forResource:code,ofType:"lproj").flatMap(Bundle.init(path:)) ?? .main
        previews=Dictionary(uniqueKeysWithValues:store.letters.map { letter in
            let preview:String
            if letter.id >= 1000,let translated=letter.translations?[code] {
                let first=translated.components(separatedBy:CharacterSet(charactersIn:".!?\n")).first?.trimmingCharacters(in:.whitespaces) ?? ""
                preview=String(first.prefix(48))+"…"
            } else { preview=bundle.localizedString(forKey:letter.preview,value:letter.preview,table:nil) }
            return (letter.id,preview)
        })
        let value=query.trimmingCharacters(in:.whitespacesAndNewlines)
        filtered=value.isEmpty ? store.letters : store.letters.filter { ($0.name+" "+(previews[$0.id] ?? $0.preview)).localizedCaseInsensitiveContains(value) }
    }
    private func tint(_ value:String)->Color {
        let palette:[String:UInt32] = ["#4e7d70":0x4E7D70,"#3d6878":0x3D6878,"#4a6875":0x4A6875,"#7d6040":0x7D6040,"#3d6880":0x3D6880,"#4a5878":0x4A5878]
        return Color(hex:palette[value] ?? 0x4E7D70)
    }
}
