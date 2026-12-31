import SwiftUI

struct VoyageHeader:View {
    let width:CGFloat
    let account:AccountStore
    let scrollState:VoyageScrollState
    let menuOpen:Bool
    @Binding var language:String
    let onMenu:()->Void
    let onHome:()->Void
    let onHelp:()->Void
    let onLogin:()->Void
    @State private var languageOpen=false
    private let languages=[("en","English"),("ja","日本語"),("es","Español"),("fr","Français"),("zh","简体中文"),("ko","한국어")]
    private var atTop:Bool { !scrollState.scrolled && !menuOpen }
    var body:some View {
        HStack(spacing:width <= 430 ? 6 : 8) {
            Button(action:onMenu) {
                HStack(spacing:8) { Text(menuOpen ? "✕" : "☰").font(.system(size:16));if width > 430 { Text(menuOpen ? "Close" : "Menu").textCase(.uppercase) } }
                    .padding(.leading,13).padding(.trailing,16).padding(.vertical,8).modifier(HeaderChip(atTop:atTop)).frame(minHeight:44).contentShape(Rectangle())
            }.accessibilityLabel(menuOpen ? "Close menu" : "Open menu")
            Button(action:onHome) {
                HStack(spacing:8) {
                    WebArtwork(name:"icon-anchor",width:20.7,height:20.7)
                    if width > 400 { Text("Eunora").font(.custom("PlayfairDisplay-SemiBold",size:18,relativeTo:.headline)) }
                }.frame(minHeight:44).contentShape(Rectangle())
            }.accessibilityLabel("Eunora Home")
            Spacer(minLength:0)
            Button(action:onHelp) {
                Text("Help").font(EunoraTheme.body(12.5,weight:.bold)).padding(.horizontal,16).padding(.vertical,8)
                    .foregroundStyle(Color(hex:0x7A5020)).background(EunoraTheme.gold.opacity(0.16),in:Capsule())
                    .overlay(Capsule().stroke(EunoraTheme.gold.opacity(0.42),lineWidth:1)).frame(minHeight:44).contentShape(Rectangle())
            }
            Button { withAnimation(.easeOut(duration:0.25)) { languageOpen.toggle() } } label: {
                HStack(spacing:6) { WebArtwork(name:"icon-global",width:14.4,height:14.4);Text("▾").font(.system(size:9)) }
                    .padding(.horizontal,12).padding(.vertical,8).modifier(HeaderChip(atTop:atTop)).frame(minHeight:44).contentShape(Rectangle())
            }.accessibilityLabel("Language")
            if account.signedIn {
                Menu(account.profile?.sailor_name ?? "Sailor") { Button("Log out") { Task { await account.signOut() } } }.frame(minHeight:44).contentShape(Rectangle())
            } else {
                Button(action:onLogin) {
                    Text("Log in").textCase(.uppercase).tracking(0.72).padding(.horizontal,14).padding(.vertical,7)
                        .modifier(HeaderChip(atTop:atTop)).frame(minHeight:44).contentShape(Rectangle())
                }.accessibilityLabel("Log in").accessibilityIdentifier("header-login")
            }
        }.font(EunoraTheme.body(12,weight:.bold)).foregroundStyle(EunoraTheme.navy).buttonStyle(.plain)
            .padding(.horizontal,12).padding(.vertical,7).frame(height:58)
            .background { if scrollState.scrolled && !menuOpen { EunoraTheme.foam.opacity(0.94).ignoresSafeArea(edges:.top) } }
            .overlay(alignment:.bottom) { if scrollState.scrolled && !menuOpen { Rectangle().fill(EunoraTheme.steel.opacity(0.3)).frame(height:1) } }
            .overlay(alignment:.topTrailing) {
                if languageOpen {
                    VStack(spacing:0) {
                        ForEach(languages,id:\.0) { code,title in
                            Button { language=code;languageOpen=false } label: {
                                HStack { Text(title);Spacer();if code==language { Text("✓") } }
                                    .font(EunoraTheme.body(14,weight:code==language ? .bold : .semibold)).padding(.horizontal,14).padding(.vertical,10)
                                    .background(code==language ? EunoraTheme.steel.opacity(0.22) : .clear,in:RoundedRectangle(cornerRadius:12))
                            }.frame(minHeight:44).contentShape(Rectangle())
                        }
                    }.padding(8).frame(width:170).background(.white.opacity(0.98),in:RoundedRectangle(cornerRadius:18))
                        .overlay(RoundedRectangle(cornerRadius:18).stroke(EunoraTheme.steel.opacity(0.25),lineWidth:1))
                        .shadow(color:EunoraTheme.navy.opacity(0.22),radius:22,y:18).offset(x:-12,y:68)
                        .transition(.opacity.combined(with:.offset(y:10)))
                }
            }
            .onChange(of:menuOpen) { _,_ in languageOpen=false }
    }
}
private struct HeaderChip:ViewModifier {
    let atTop:Bool
    func body(content:Content)->some View {
        content.foregroundStyle(Color(hex:0x3A5A72)).background(atTop ? .white.opacity(0.35) : EunoraTheme.steel.opacity(0.18),in:Capsule())
            .overlay(Capsule().stroke(EunoraTheme.steel.opacity(atTop ? 0.45 : 0.3),lineWidth:1))
    }
}
