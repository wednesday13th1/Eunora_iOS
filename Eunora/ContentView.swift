import SwiftUI

struct ContentView: View {
    @AppStorage("eunora-language") private var language = "en"
    @State private var account = AccountStore()
    @State private var sailorDraft=SailorDraft()
    @State private var lighthouseDraft=LighthouseDraft()
    @State private var letterStore=LetterStore()
    @State private var crewDraft=CrewDraft()
    @State private var showLetterShelf=false
    @State private var infoKind:String?
    @State private var shelfOpenTask:Task<Void,Never>?
    @State private var wipeTarget:String?
    @State private var wipeProgress:CGFloat=0
    @State private var wipeTask:Task<Void,Never>?
    @State private var menuOpen = false
    @State private var showIntro = true
    @State private var introRevealed=false
    @State private var introProgress:CGFloat=0
    @State private var showAuth = false
    @State private var openLetter: WebLetter?
    @State private var showLegacy = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { scroll in
                ZStack(alignment: .top) {
                    ScrollView {
                        VStack(spacing: 0) {
                            HeroView(height: geometry.size.height) { go("destination", scroll) }.modifier(IntroHeroMask(active:showIntro,revealed:introRevealed,progress:introProgress)).modifier(WebPageWipe(id:"hero",target:wipeTarget,progress:wipeProgress)).modifier(StickyWebSection(viewportHeight:geometry.size.height)).id("hero")
                            DestinationView(account: account, onLogin: login).modifier(WebPageWipe(id:"destination",target:wipeTarget,progress:wipeProgress)).id("destination")
                            QuestsView(account: account, onLogin: login).modifier(WebPageWipe(id:"quests",target:wipeTarget,progress:wipeProgress)).id("quests")
                            VoyageAheadView(viewportHeight:geometry.size.height).modifier(WebPageWipe(id:"storm",target:wipeTarget,progress:wipeProgress)).modifier(StickyWebSection(viewportHeight:geometry.size.height)).id("storm")
                            LettersView(store:letterStore,viewport:geometry.size,onOpen:{ openLetter=$0 },onShelf:{ showLetterShelf=true },onLogin:login).modifier(WebPageWipe(id:"letters",target:wipeTarget,progress:wipeProgress)).id("letters")
                            CrewView(account:account,onLogin:login,draft:crewDraft,viewportWidth:geometry.size.width).modifier(WebPageWipe(id:"chat",target:wipeTarget,progress:wipeProgress)).modifier(StickyWebSection(viewportHeight:geometry.size.height)).id("chat")
                            SailorView(account: account, onLogin: login, draft:sailorDraft).modifier(WebPageWipe(id:"sailor",target:wipeTarget,progress:wipeProgress)).id("sailor")
                            VisitorNotebookView(onLogin: login).modifier(WebPageWipe(id:"notebook",target:wipeTarget,progress:wipeProgress)).id("notebook")
                            CommentBoxView(onLogin: login).modifier(WebPageWipe(id:"feedback",target:wipeTarget,progress:wipeProgress)).id("feedback")
                            LighthouseView(draft:lighthouseDraft).modifier(WebPageWipe(id:"lighthouse",target:wipeTarget,progress:wipeProgress)).id("lighthouse")
                            ShoreView { go($0, scroll) }.modifier(WebPageWipe(id:"shore",target:wipeTarget,progress:wipeProgress)).modifier(StickyWebSection(viewportHeight:geometry.size.height,finalSection:true)).id("shore")
                            footer
                        }
                    }
                    .accessibilityIdentifier("voyage-scroll")
                    .coordinateSpace(name:"voyage")
                    .safeAreaInset(edge: .top, spacing: 0) { topBar(scroll,width:geometry.size.width).opacity(showIntro && !introRevealed ? 0 : 1) }
                    .accessibilityHidden(showIntro || menuOpen || showAuth || showLetterShelf || infoKind != nil || openLetter != nil)
                    .background(EunoraTheme.foam)

                    if showIntro {
                        IntroOverlay(onGrow:{
                            introRevealed=true
                            Task { @MainActor in
                                await Task.yield()
                                withAnimation(.timingCurve(0.65,0,0.25,1,duration:1.7)) { introProgress=1 }
                            }
                        },onComplete:{ showIntro=false }).zIndex(30)
                    }
                    if menuOpen {
                        MainMenuView(onGo: { id in menuOpen = false; go(id, scroll, wipe:true) }, onClose: { menuOpen = false }, onLogin: login)
                            .transition(.opacity)
                    }
                    if showAuth {
                        AuthenticationView(account: account) { showAuth = false }
                            .transition(.opacity).zIndex(10)
                    }
                    if showLetterShelf {
                        LetterShelfView(store:letterStore,onOpen:{ letter in
                            showLetterShelf=false
                            shelfOpenTask?.cancel()
                            shelfOpenTask=Task { @MainActor in
                                do { try await Task.sleep(for:.milliseconds(reduceMotion ? 0 : 720)) } catch { return }
                                openLetter=letter
                            }
                        },onClose:{ showLetterShelf=false }).zIndex(15)
                    }
                    if let letter = openLetter {
                        LetterScrollView(letter:letter,onClose:{ openLetter=nil },heartCount:letterStore.hearts[LetterStore.key(letter.id)] ?? 0,onHeart:{ openLetter=nil; login() }).zIndex(20)
                    }
                    if let infoKind { InformationView(kind:infoKind,onClose:{ self.infoKind=nil }).zIndex(40) }
                }
                .task { if !ProcessInfo.processInfo.arguments.contains("--ui-testing") { await account.restore() } }
                .onOpenURL { url in
                    let section = url.host ?? "hero"
                    go(section, scroll)
                }
            }
        }
        .environment(\.eunoraMotionActive,openLetter == nil && !showLetterShelf && infoKind == nil && !showAuth && !menuOpen && !showIntro)
        .environment(\.locale,Locale(identifier:language))
        .font(EunoraTheme.body())
        .foregroundStyle(EunoraTheme.navy)
        .preferredColorScheme(.light)
        .onDisappear { shelfOpenTask?.cancel(); wipeTask?.cancel() }
        .sheet(isPresented: $showLegacy) { LegacyItemsView() }
    }
    private func login() { menuOpen = false; showAuth = true }
    private func go(_ id:String,_ scroll:ScrollViewProxy,wipe:Bool=false) {
        wipeTask?.cancel()
        if !wipe || reduceMotion {
            wipeTarget=nil
            withAnimation(reduceMotion ? nil : .easeInOut(duration:0.5)) { scroll.scrollTo(id,anchor:.top) }
            return
        }
        wipeTarget=id; wipeProgress=0
        scroll.scrollTo(id,anchor:.top)
        wipeTask=Task { @MainActor in
            await Task.yield()
            guard !Task.isCancelled else { return }
            withAnimation(.timingCurve(0.7,0,0.2,1,duration:1.1).delay(0.22)) { wipeProgress=1 }
            do { try await Task.sleep(for:.milliseconds(1900)) } catch { return }
            wipeTarget=nil
        }
    }
    private func topBar(_ scroll: ScrollViewProxy,width:CGFloat) -> some View {
        HStack(spacing: 6) {
            Button { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.28)) { menuOpen.toggle() } } label: {
                HStack(spacing:8) { Text(menuOpen ? "✕" : "☰"); if width > 430 { Text(menuOpen ? "Close" : "Menu") } }.padding(.horizontal,12).frame(minWidth:44,minHeight:44).background(EunoraTheme.steel.opacity(0.18),in:Capsule())
            }.accessibilityLabel(menuOpen ? "Close menu" : "Open menu")
            Button { go("hero", scroll) } label: { HStack(spacing:6) { WebArtwork(name: "icon-anchor", width: 24, height: 24); if width > 400 { Text("Eunora").font(EunoraTheme.display(18)) } } }
                .accessibilityLabel("Eunora Home")
            Spacer(minLength: 0)
            Button("Help") { go("lighthouse", scroll) }
                .padding(.horizontal, 14).frame(minHeight: 44)
                .background(EunoraTheme.gold.opacity(0.15), in: Capsule())
            Menu {
                ForEach([("en","English"),("ja","日本語"),("es","Español"),("fr","Français"),("zh","简体中文"),("ko","한국어")],id: \.0) { code,label in
                    Button(label) { language=code }
                }
            } label: {
                HStack(spacing:4) { WebArtwork(name:"icon-global",width:16,height:16); Text("▾") }.frame(width:48,height:44)
                    .background(.white.opacity(0.5),in:Capsule())
            }.accessibilityLabel("Language")
            if account.signedIn {
                Menu(account.profile?.sailor_name ?? "Sailor") {
                    Button("Log out") { Task { await account.signOut() } }
                }.frame(minHeight: 44)
            } else {
                Button("Log in", action: login)
                    .padding(.horizontal, 16).frame(minHeight: 44)
                    .background(EunoraTheme.steel.opacity(0.18), in: Capsule())
            }
        }
        .font(EunoraTheme.body(12, weight: .bold))
        .padding(.horizontal, 12).padding(.vertical, 5)
        .background(EunoraTheme.foam.opacity(0.96))
        .buttonStyle(.plain)
    }
    private var footer: some View {
        VStack(spacing: 20) {
            WebArtwork(name: "AnchorImage", width: 32, height: 32)
            Text("Eunora").font(EunoraTheme.display(26))
            Text("This website is a supportive space, not a substitute for medical care. If you are struggling, please reach out to a healthcare professional or one of the resources in the Lighthouse section.")
                .font(EunoraTheme.body(13)).lineSpacing(6).multilineTextAlignment(.center)
            HStack(spacing:16) {
                ForEach([("about","About Eunora"),("privacy","Privacy"),("terms","Terms"),("rules","Crew rules")],id:\.0) { id,title in
                    Button(title) { infoKind=id }.font(EunoraTheme.body(12)).frame(minHeight:44)
                }
            }
            Text("Made with care for anyone navigating the storm.").font(EunoraTheme.body(12))
            // The pre-existing SwiftData records remain available and use the original schema.
            Button("Saved items on this device") { showLegacy = true }.font(EunoraTheme.body(12))
        }.foregroundStyle(EunoraTheme.muted).padding(EunoraTheme.pageInset).padding(.vertical, 36).frame(maxWidth: .infinity)
    }
}

struct MainMenuView: View {
    let onGo: (String) -> Void
    let onClose: () -> Void
    let onLogin: () -> Void
    @State private var expanded: String?
    private let groups: [(String, [(String,String)])] = [
        ("Voyage",[("destination","Choose destination"),("quests","Quests"),("storm","Your voyage ahead")]),
        ("Community",[("letters","Letters in bottles"),("chat","Crew chat"),("feedback","Comment box")]),
        ("My ship",[("sailor","Sailor & cabin"),("notebook","Notebook")]),
        ("Learn & help",[("lighthouse","The Lighthouse"),("shore","Stay connected")])
    ]
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack { Spacer(); Button("✕",action:onClose).frame(width:44,height:44).accessibilityLabel("Close menu") }
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Button("Home") { onGo("hero") }.font(EunoraTheme.display(34))
                    ForEach(groups.indices, id: \.self) { index in
                        let group = groups[index]
                        Button { expanded = expanded == group.0 ? nil : group.0 } label: {
                            HStack { Text(LocalizedStringKey(group.0)).font(EunoraTheme.display(34)); Spacer(); Text(expanded == group.0 ? "−" : "+") }.frame(minHeight:44).contentShape(Rectangle())
                        }
                        .accessibilityLabel(group.0).accessibilityValue(expanded == group.0 ? "Expanded" : "Collapsed")
                        if expanded == group.0 {
                            ForEach(group.1, id: \.0) { id, label in
                                Button(label) { onGo(id) }.font(EunoraTheme.body(16)).padding(.leading, 12).frame(minHeight:44)
                            }
                        }
                    }
                }.frame(maxWidth:.infinity,alignment:.leading)
            }
            HStack { Button("Get help now") { onGo("lighthouse") }; Spacer(); Button("Log in",action:onLogin) }
                .font(EunoraTheme.body(13,weight:.bold)).frame(minHeight:44)
        }.padding(32).frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading).background(LinearGradient(colors:[Color(hex:0xF8F3EE),EunoraTheme.foam],startPoint:.top,endPoint:.bottom))
            .buttonStyle(.plain).accessibilityAddTraits(.isModal)
    }
}

struct VisitorNote: View {
    let text: String
    let onLogin: () -> Void
    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment:.top,spacing:6) { WebArtwork(name:"icon-lock",width:16,height:16); Text(LocalizedStringKey(text)).font(EunoraTheme.body(14)).lineSpacing(7) }
            Button("Log in or sign up",action:onLogin).buttonStyle(WebButtonStyle())
        }.multilineTextAlignment(.leading).padding(.horizontal,18).padding(.vertical,12)
            .foregroundStyle(Color(hex:0x5A4020))
            .background(EunoraTheme.gold.opacity(0.12),in:RoundedRectangle(cornerRadius:18))
            .overlay(RoundedRectangle(cornerRadius:18).stroke(EunoraTheme.gold.opacity(0.3),lineWidth:1))
    }
}
