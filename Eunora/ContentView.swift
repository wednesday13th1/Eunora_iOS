import SwiftUI

struct ContentView: View {
    @AppStorage("eunora-language") private var language = "en"
    @State private var account = AccountStore()
    @State private var sailorDraft=SailorDraft()
    @State private var lighthouseDraft=LighthouseDraft()
    @State private var letterStore=LetterStore()
    @State private var crewDraft=CrewDraft()
    @State private var scrollState=VoyageScrollState()
    @State private var sectionLayout=VoyageLayout()
    @State private var scrollPosition=ScrollPosition(y:0)
    @State private var footerHeight:CGFloat=0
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
    @State private var authReason:String?
    @State private var openLetter: WebLetter?
    @State private var showLegacy = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let viewport=CGSize(width:geometry.size.width,height:geometry.size.height+geometry.safeAreaInsets.top+geometry.safeAreaInsets.bottom)
            ScrollViewReader { scroll in
                ZStack(alignment: .top) {
                    ScrollView {
                        VStack(spacing: 0) {
                            HeroView(height:viewport.height,introPlays:true) { go("destination", scroll) }.modifier(VoyageSectionPosition(id:"hero",layout:sectionLayout)).modifier(IntroHeroMask(active:showIntro,revealed:introRevealed,progress:introProgress)).modifier(WebPageWipe(id:"hero",target:wipeTarget,progress:wipeProgress)).modifier(StickyWebSection(viewportHeight:viewport.height)).id("hero").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="hero" } }
                            DestinationView(account: account, onLogin: { login(reason:"Create a free account to choose your destination and set sail.") }).modifier(VoyageSectionPosition(id:"destination",layout:sectionLayout)).modifier(IncomingStackSection(viewportHeight:viewport.height)).modifier(WebPageWipe(id:"destination",target:wipeTarget,progress:wipeProgress)).id("destination").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="destination" } }
                            QuestsView(account: account, onLogin: { login(reason:"Create a free account to tick off tasks, earn XP and save your progress.") }).modifier(VoyageSectionPosition(id:"quests",layout:sectionLayout)).modifier(WebPageWipe(id:"quests",target:wipeTarget,progress:wipeProgress)).id("quests").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="quests" } }
                            VoyageAheadView(viewportHeight:viewport.height).modifier(VoyageSectionPosition(id:"storm",layout:sectionLayout)).modifier(WebPageWipe(id:"storm",target:wipeTarget,progress:wipeProgress)).modifier(StickyWebSection(viewportHeight:viewport.height)).id("storm").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="storm" } }
                            LettersView(store:letterStore,viewport:viewport,onOpen:{ openLetter=$0 },onShelf:{ showLetterShelf=true },onLogin:login).modifier(VoyageSectionPosition(id:"letters",layout:sectionLayout)).modifier(IncomingStackSection(viewportHeight:viewport.height)).modifier(WebPageWipe(id:"letters",target:wipeTarget,progress:wipeProgress)).id("letters").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="letters" } }
                            CrewView(account:account,onLogin:login,draft:crewDraft,viewportWidth:geometry.size.width).modifier(VoyageSectionPosition(id:"chat",layout:sectionLayout)).modifier(WebPageWipe(id:"chat",target:wipeTarget,progress:wipeProgress)).modifier(StickyWebSection(viewportHeight:viewport.height)).id("chat").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="chat" } }
                            SailorView(account: account, onLogin: { login(reason:"Create a free account to save your avatar and cabin.") }, draft:sailorDraft).modifier(VoyageSectionPosition(id:"sailor",layout:sectionLayout)).modifier(IncomingStackSection(viewportHeight:viewport.height)).modifier(WebPageWipe(id:"sailor",target:wipeTarget,progress:wipeProgress)).id("sailor").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="sailor" } }
                            VisitorNotebookView(onLogin: { login(reason:"Create a free account to plan your day and keep a private journal.") }).modifier(VoyageSectionPosition(id:"notebook",layout:sectionLayout)).modifier(WebPageWipe(id:"notebook",target:wipeTarget,progress:wipeProgress)).id("notebook").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="notebook" } }
                            CommentBoxView(onLogin: { login(reason:"Create a free account to send a comment.") }).modifier(VoyageSectionPosition(id:"feedback",layout:sectionLayout)).modifier(WebPageWipe(id:"feedback",target:wipeTarget,progress:wipeProgress)).id("feedback").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="feedback" } }
                            LighthouseView(draft:lighthouseDraft).modifier(VoyageSectionPosition(id:"lighthouse",layout:sectionLayout)).modifier(WebPageWipe(id:"lighthouse",target:wipeTarget,progress:wipeProgress)).id("lighthouse").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="lighthouse" } }
                            ShoreView { go($0, scroll) }.modifier(VoyageSectionPosition(id:"shore",layout:sectionLayout)).modifier(WebPageWipe(id:"shore",target:wipeTarget,progress:wipeProgress)).modifier(StickyWebSection(viewportHeight:viewport.height,finalSection:true,nextHeight:footerHeight)).id("shore").onScrollVisibilityChange(threshold:0.35) { if $0 { scrollState.activeSection="shore" } }
                            footer { go($0,scroll) }.onGeometryChange(for:CGFloat.self) { $0.size.height } action:{footerHeight=$0}
                        }.coordinateSpace(name:"voyage-content")
                    }
                    .scrollPosition($scrollPosition)
                    .scrollEdgeEffectHidden()
                    .scrollDisabled(showIntro || menuOpen)
                    .accessibilityIdentifier("voyage-scroll")
                    .coordinateSpace(name:"voyage")
                    .ignoresSafeArea()
                    .onScrollGeometryChange(for:VoyageScrollSample.self) { g in
                        let y=max(0,g.contentOffset.y+g.contentInsets.top)
                        return VoyageScrollSample(progress:min(1,y/max(1,g.contentSize.height-g.containerSize.height)),scrolled:y>40)
                    } action:{ _,value in
                        scrollState.scrolled=value.scrolled
                        withAnimation(reduceMotion ? nil : .interpolatingSpring(mass:0.6,stiffness:70,damping:24,initialVelocity:0)) { scrollState.progress=value.progress }
                    }
                    .accessibilityHidden(showIntro || menuOpen || showAuth || showLetterShelf || infoKind != nil || openLetter != nil)
                    .background(EunoraTheme.foam)
                    .blur(radius:modalBackdropBlur)

                    VoyageHeader(width:viewport.width,account:account,scrollState:scrollState,menuOpen:menuOpen,language:$language,onMenu:{
                        withAnimation(reduceMotion ? nil : .timingCurve(0.25,0.1,0.25,1,duration:menuOpen ? 0.25 : 0.35)) { menuOpen.toggle() }
                    },onHome:{ go("hero",scroll) },onHelp:{ go("lighthouse",scroll) },onLogin:login)
                        .opacity(showIntro && !introRevealed ? 0 : 1).animation(.easeInOut(duration:0.9).delay(0.3),value:introRevealed)
                        .blur(radius:modalBackdropBlur)
                        .accessibilityHidden((showIntro && !introRevealed) || showAuth || showLetterShelf || infoKind != nil || openLetter != nil).zIndex(6)
                    ScrollBoatView(state:scrollState).offset(y:53).opacity(showIntro && !introRevealed ? 0 : 1).blur(radius:modalBackdropBlur).zIndex(7)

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
                        MainMenuView(activeSection:scrollState.activeSection,onGo: { id in withAnimation(reduceMotion ? nil : .timingCurve(0.25,0.1,0.25,1,duration:0.25)) { menuOpen=false };go(id,scroll,wipe:true) }, onClose: { withAnimation { menuOpen=false } }, onLogin:login)
                            .transition(.asymmetric(insertion:.opacity.combined(with:.offset(y:10)),removal:.opacity))
                    }
                    if showAuth {
                        AuthenticationView(account:account,reason:authReason,onHelp:{go("lighthouse",scroll)}) { showAuth=false }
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
                .simultaneousGesture(TapGesture().onEnded { if showIntro { showIntro=false } })
                .overlay(alignment:.bottom) { AnnouncementBanner().zIndex(120) }
                .task { if !ProcessInfo.processInfo.arguments.contains("--ui-testing") { await account.restore() } }
                .onOpenURL { url in
                    let section = url.host ?? "hero"
                    go(section, scroll)
                }
            }.onAppear {sectionLayout.safeTop=geometry.safeAreaInsets.top}
                .onChange(of:geometry.safeAreaInsets.top) { _,value in sectionLayout.safeTop=value }
        }
        .environment(\.eunoraMotionActive,openLetter == nil && !showLetterShelf && infoKind == nil && !showAuth && !menuOpen && !showIntro)
        .environment(\.locale,Locale(identifier:language))
        .font(EunoraTheme.body())
        .foregroundStyle(EunoraTheme.navy)
        .preferredColorScheme(.light)
        .onDisappear { shelfOpenTask?.cancel(); wipeTask?.cancel() }
        .sheet(isPresented: $showLegacy) { LegacyItemsView() }
    }
    private func login() { login(reason:nil) }
    private var modalBackdropBlur:CGFloat {
        if openLetter != nil { return EunoraTheme.letterBackdropBlur }
        if showLetterShelf || infoKind != nil { return EunoraTheme.dialogBackdropBlur }
        return 0
    }
    private func login(reason:String?) { authReason=reason;menuOpen=false;showAuth=true }
    private func go(_ id:String,_ scroll:ScrollViewProxy,wipe:Bool=false) {
        wipeTask?.cancel()
        if !wipe || reduceMotion {
            wipeTarget=nil
            withAnimation(reduceMotion ? nil : .easeInOut(duration:0.5)) { scrollToSection(id,proxy:scroll) }
            return
        }
        wipeTarget=id; wipeProgress=0
        scrollToSection(id,proxy:scroll)
        wipeTask=Task { @MainActor in
            await Task.yield()
            guard !Task.isCancelled else { return }
            withAnimation(.timingCurve(0.7,0,0.2,1,duration:1.1).delay(0.22)) { wipeProgress=1 }
            do { try await Task.sleep(for:.milliseconds(1900)) } catch { return }
            wipeTarget=nil
        }
    }
    private func scrollToSection(_ id:String,proxy:ScrollViewProxy) {
        if let top=sectionLayout.top[id] { scrollPosition.scrollTo(y:max(0,top-sectionLayout.safeTop)) }
        else { proxy.scrollTo(id,anchor:.top) }
    }
    private func footer(_ onGo:@escaping(String)->Void)->some View {
        VStack(spacing:0) {
            WebArtwork(name:"AnchorImage",width:40,height:40).padding(.bottom,16)
            Text("Eunora").font(EunoraTheme.display(20,italic:true)).foregroundStyle(EunoraTheme.navy).padding(.bottom,12)
            WebText("This website is a supportive space, not a substitute for medical care. If you are struggling, please reach out to a healthcare professional or one of the resources in the Lighthouse section.",size:13,lineHeight:22.1,color:0x6A8A98,centered:true).frame(maxWidth:480).padding(.bottom,28)
            WebFlowLayout(gap:24,centered:true) {
                ForEach([("hero","Home"),("destination","Destination"),("quests","Quests"),("letters","Letters"),("sailor","My Sailor"),("chat","Crew"),("lighthouse","Lighthouse")],id:\.0) { id,label in
                    Button(label.uppercased()) { onGo(id) }.font(EunoraTheme.body(13,weight:.bold)).tracking(0.78).frame(minHeight:44)
                }
            }.padding(.bottom,28)
            WebFlowLayout(gap:20,centered:true) {
                ForEach([("about","About Eunora"),("privacy","Privacy"),("terms","Terms"),("rules","Crew rules")],id:\.0) { id,title in
                    Button(title) { infoKind=id }.font(EunoraTheme.body(13)).frame(minHeight:44)
                }
            }.padding(.bottom,14)
            WebText("Made with care for anyone navigating the storm. ❤︎",size:12,lineHeight:18,color:0x8A9AAA,centered:true)
            Button("Saved items on this device") { showLegacy=true }.font(EunoraTheme.body(12)).frame(minHeight:44).padding(.top,12)
        }.buttonStyle(.plain).foregroundStyle(EunoraTheme.muted).padding(.horizontal,24).padding(.top,48).padding(.bottom,32).frame(maxWidth:.infinity)
            .background(EunoraTheme.foam.opacity(0.55)).shadow(color:EunoraTheme.navy.opacity(0.1),radius:20,y:-10).overlay(alignment:.top){ Rectangle().fill(.white.opacity(0.65)).frame(height:1) }
    }
}

struct MainMenuView: View {
    @AppStorage("eunora-language") private var language="en"
    var activeSection="hero"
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
        GeometryReader { geometry in
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Button { onGo("hero") } label:{ WebText("Home",size:32,lineHeight:36.8,serif:true,color:0x6F88A3,tracking:-0.16).padding(.vertical,10) }.accessibilityLabel("Home")
                    ForEach(groups.indices, id: \.self) { index in
                        let group = groups[index]
                        Button { expanded = expanded == group.0 ? nil : group.0 } label: {
                            HStack { WebText(group.0,size:32,lineHeight:36.8,serif:true,color:expanded == group.0 ? 0x2C4A5C : 0x6F88A3,tracking:-0.16); Spacer(); Text(expanded == group.0 ? "−" : "+").font(EunoraTheme.body(28,weight:.light)).foregroundStyle(EunoraTheme.steel).padding(.leading,16) }.padding(.vertical,10).frame(minHeight:44).contentShape(Rectangle())
                        }
                        .accessibilityLabel(group.0).accessibilityValue(expanded == group.0 ? "Expanded" : "Collapsed")
                        if expanded == group.0 {
                            ForEach(group.1, id: \.0) { id, label in
                                Button(label) { onGo(id) }.font(EunoraTheme.body(18,weight:id == activeSection ? .bold : .semibold)).foregroundStyle(Color(hex:id == activeSection ? 0x2C4A5C : 0x4A6A82)).padding(.leading,16).padding(.vertical,10).frame(minHeight:44).overlay(alignment:.leading) { Rectangle().fill(EunoraTheme.steel.opacity(id == activeSection ? 1 : 0.35)).frame(width:3) }
                            }
                        }
                    }
                }.frame(maxWidth:820,alignment:.leading).padding(.horizontal,max(24,min(80,geometry.size.width*0.08))).padding(.top,92).padding(.bottom,24)
            }
            WebFlowLayout(gap:14,centered:true) {
                Button("Get help now") { onGo("lighthouse") }.frame(minHeight:44)
                Picker("Language",selection:$language) {
                    ForEach([("en","English"),("ja","日本語"),("es","Español"),("fr","Français"),("zh","简体中文"),("ko","한국어")],id:\.0) { code,label in Text(label).tag(code) }
                }.pickerStyle(.menu).labelsHidden().tint(EunoraTheme.navy).frame(minHeight:44)
                Button("Log in",action:onLogin).frame(minHeight:44)
            }
                .font(EunoraTheme.body(12.5,weight:.bold)).textCase(.uppercase).tracking(2.25).padding(.horizontal,18).padding(.vertical,6).frame(minHeight:56).background(Color(hex:0xEEF1F5))
        }.frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading).background(Color(hex:0xF8F6F2).ignoresSafeArea())
            .buttonStyle(.plain)
            .onAppear { expanded=groups.first{ $0.1.contains{$0.0 == activeSection} }?.0 }
        }
    }
}

struct VisitorNote: View {
    let text: String
    let onLogin: () -> Void
    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment:.top,spacing:6) { WebArtwork(name:"icon-lock",width:16,height:16); WebText(text,size:14,lineHeight:21,color:0x5A4020) }
            Button("Log in or sign up",action:onLogin).buttonStyle(WebButtonStyle(size:13,horizontal:20,vertical:9))
        }.multilineTextAlignment(.leading).padding(.horizontal,18).padding(.vertical,12)
            .foregroundStyle(Color(hex:0x5A4020))
            .background(EunoraTheme.gold.opacity(0.12),in:RoundedRectangle(cornerRadius:18))
            .overlay(RoundedRectangle(cornerRadius:18).stroke(EunoraTheme.gold.opacity(0.3),lineWidth:1))
    }
}
