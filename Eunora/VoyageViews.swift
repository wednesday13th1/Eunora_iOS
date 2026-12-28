import SwiftUI

struct HeroView: View {
    let height: CGFloat
    let onEnter: () -> Void
    var body: some View {
        ZStack(alignment:.bottom) {
            LinearGradient(stops:[.init(color:EunoraTheme.foam,location:0),.init(color:Color(hex:0xA8C8DD),location:0.24),.init(color:Color(hex:0xB8CEDD),location:0.52),.init(color:EunoraTheme.sky,location:0.76),.init(color:EunoraTheme.foam,location:1)],startPoint:.top,endPoint:.bottom)
            HeroSkyView()
            VStack(spacing: 0) {
                Text("YOUR JOURNEY. YOUR PACE. YOUR DESTINATION.").font(EunoraTheme.body(12,weight:.bold)).tracking(2.64).padding(.bottom,16)
                Text("\(Text("Chart your course to").foregroundStyle(.white)) \(Text("brighter waters.").italic().foregroundStyle(Color(hex:0xF0E0A0)))")
                    .font(EunoraTheme.display(40)).lineSpacing(6).padding(.bottom,24)
                Text("A safe haven for teens navigating anorexia and recovery. Choose your favorite destination, read warm letters from survivors, join your crew, find your lighthouse, and sail towards what makes you feel whole.")
                    .font(EunoraTheme.body(18)).lineSpacing(9).foregroundStyle(.white.opacity(0.85)).padding(.bottom,40)
                Button(action:onEnter) {
                    HStack(spacing:8) { WebArtwork(name:"Anchor",width:29,height:18); Text("Begin the Journey") }
                        .font(EunoraTheme.body(16,weight:.bold)).padding(.horizontal,40).padding(.vertical,16)
                        .background(.white.opacity(0.26),in:Capsule()).overlay(Capsule().stroke(.white.opacity(0.5)))
                }.buttonStyle(.plain).accessibilityIdentifier("begin-journey")
            }.foregroundStyle(.white.opacity(0.85)).multilineTextAlignment(.center).padding(.horizontal,EunoraTheme.pageInset)
                .padding(.vertical,80).frame(maxWidth:680).frame(maxWidth:.infinity,maxHeight:.infinity)
            OceanWaves().frame(height:130).allowsHitTesting(false)
        }.frame(minHeight:max(height,680))
    }
}

private struct WaveShape: Shape {
    var variant: Int
    func path(in rect: CGRect) -> Path {
        var p = Path()
        if variant == 0 {
            p.move(to:CGPoint(x:0,y:40)); p.addCurve(to:CGPoint(x:600,y:40),control1:CGPoint(x:150,y:80),control2:CGPoint(x:350,y:0)); p.addCurve(to:CGPoint(x:1200,y:40),control1:CGPoint(x:850,y:80),control2:CGPoint(x:1050,y:0))
        } else if variant == 1 {
            p.move(to:CGPoint(x:0,y:50)); p.addCurve(to:CGPoint(x:600,y:35),control1:CGPoint(x:200,y:10),control2:CGPoint(x:400,y:70)); p.addCurve(to:CGPoint(x:1200,y:30),control1:CGPoint(x:800,y:0),control2:CGPoint(x:1000,y:60))
        } else {
            p.move(to:CGPoint(x:0,y:30)); p.addCurve(to:CGPoint(x:500,y:50),control1:CGPoint(x:100,y:60),control2:CGPoint(x:300,y:20)); p.addCurve(to:CGPoint(x:1200,y:45),control1:CGPoint(x:700,y:80),control2:CGPoint(x:900,y:20))
        }
        p.addLine(to:CGPoint(x:1200,y:80)); p.addLine(to:CGPoint(x:0,y:80)); p.closeSubpath()
        return p.applying(CGAffineTransform(scaleX:rect.width/1200,y:rect.height/80))
    }
}
struct OceanWaves: View {
    var colors:[Color] = [EunoraTheme.sky,EunoraTheme.steel,Color(hex:0x7A9AB0)]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.eunoraMotionActive) private var motionActive
    @Environment(\.scenePhase) private var scenePhase
    @State private var visible = false
    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval:1/60, paused:reduceMotion || !visible || !motionActive || scenePhase != .active)) { context in
                let time = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
                ZStack(alignment:.bottom) {
                    ForEach(0..<3) { index in
                        let duration = [10.0,14,18][index]
                        let phase = time.truncatingRemainder(dividingBy:duration)/duration
                        HStack(spacing:0) {
                            WaveShape(variant:index).fill(colors[index].opacity([0.5,0.65,0.9][index]))
                            WaveShape(variant:index).fill(colors[index].opacity([0.5,0.65,0.9][index]))
                        }.frame(width:geo.size.width*2,height:geo.size.height * [1,0.75,0.55][index])
                            .offset(x:-geo.size.width * (index == 1 ? 1-phase : phase))
                    }
                }.frame(width:geo.size.width,height:geo.size.height,alignment:.bottomLeading).clipped()
            }
        }.onScrollVisibilityChange(threshold:0.01) { visible=$0 }.onDisappear { visible = false }.accessibilityHidden(true)
    }
}

struct DestinationView: View {
    let account: AccountStore
    let onLogin: () -> Void
    var body: some View {
        VStack(spacing:52) {
            SectionHeading(eyebrow:"Where are you sailing?",title:"Choose your",emphasis:"destination",detail:"Recovery is a journey toward somewhere beautiful. Pick the place that calls to your heart.")
            VisitorNote(text:"Create a free account to choose your destination and set sail. You can look at every place first!",onLogin:onLogin)
            LazyVGrid(columns:[GridItem(.adaptive(minimum:188),spacing:14)],spacing:14) {
                ForEach(WebCatalog.shared.destinations) { destination in
                    Button(action:onLogin) {
                        VStack(spacing:12) {
                            WebArtwork(name:destination.asset,width:92,height:76)
                            Text(LocalizedStringKey(destination.label)).font(EunoraTheme.body(15,weight:.bold))
                            Text(LocalizedStringKey(destination.tagline)).font(EunoraTheme.body(13)).lineSpacing(7).foregroundStyle(EunoraTheme.muted)
                        }.multilineTextAlignment(.center).frame(maxWidth:.infinity).padding(.horizontal,18).padding(.vertical,22)
                            .background(Color(hex:0xF8F3EE).opacity(0.75),in:RoundedRectangle(cornerRadius:20))
                    }.buttonStyle(.plain)
                }
            }
        }.padding(.horizontal,EunoraTheme.pageInset).padding(.top,EunoraTheme.sectionTop).padding(.bottom,EunoraTheme.sectionBottom).frame(maxWidth:.infinity)
            .background(OceanLifeView())
            .background(LinearGradient(colors:[EunoraTheme.foam,EunoraTheme.sky,EunoraTheme.steel],startPoint:.top,endPoint:.bottom))
            .overlay(alignment:.bottom) { OceanWaves(colors:[EunoraTheme.steel,Color(hex:0x7A9AB0),EunoraTheme.deep]).frame(height:110).allowsHitTesting(false) }
    }
}

struct QuestsView: View {
    let account: AccountStore
    let onLogin: () -> Void
    @Environment(\.scenePhase) private var scenePhase
    @State private var day = DailyRotation.today()
    @State private var categories: [(QuestCategory,[WebQuest])] = QuestSnapshot.initial
    var body: some View {
        VStack(spacing:32) {
            SectionHeading(eyebrow:"Ship's quest log",title:"Daily",emphasis:"Voyage Tasks",detail:"Small acts of self-care are how you sail towards your destination. Each task earns XP, which also become Gold Anchors to spend on your sailor and cabin.")
            VisitorNote(text:"Create a free account to tick off tasks, earn XP and save your progress. You can look around as much as you like!",onLogin:onLogin)
            VStack(spacing:12) {
                WebArtwork(name:"Bucket",width:60,height:60)
                Text("Deckhand").font(EunoraTheme.body(16,weight:.bold))
                Text("\(account.profile?.total_xp ?? 0) / 4,000 XP · \(account.profile?.total_xp ?? 0) Gold Anchors").font(EunoraTheme.body(13))
                Capsule().fill(EunoraTheme.steel.opacity(0.2)).frame(height:8)
            }.modifier(WebCard())
            ForEach(categories, id: \.0.id) { category, quests in
                VStack(alignment:.leading,spacing:18) {
                    HStack { WebArtwork(name:category.asset,width:48,height:30); VStack(alignment:.leading,spacing:4) {
                        Text(LocalizedStringKey(category.label)).font(EunoraTheme.body(16,weight:.bold))
                        Text(LocalizedStringKey(category.detail)).font(EunoraTheme.body(12)).foregroundStyle(EunoraTheme.muted)
                    } }
                    ForEach(quests) { quest in
                        Button(action:onLogin) {
                            HStack(alignment:.top,spacing:10) {
                                RoundedRectangle(cornerRadius:5).stroke(EunoraTheme.steel,lineWidth:1.5).frame(width:22,height:22)
                                VStack(alignment:.leading,spacing:6) {
                                    Text(LocalizedStringKey(quest.text)).font(EunoraTheme.body(14)).lineSpacing(5)
                                    Text("+\(quest.xp) XP · +\(quest.xp) Gold Anchors").font(EunoraTheme.body(11,weight:.bold)).foregroundStyle(EunoraTheme.deep)
                                }.frame(maxWidth:.infinity,alignment:.leading)
                            }.padding(.vertical,6)
                        }.buttonStyle(.plain)
                    }
                }.modifier(WebCard()).modifier(WebCardMotion())
            }
            BonusQuestView()
        }.padding(.horizontal,EunoraTheme.pageInset).padding(.top,EunoraTheme.sectionTop).padding(.bottom,EunoraTheme.sectionBottom).frame(maxWidth:.infinity)
            .background(LinearGradient(colors:[Color(hex:0xF8F3EE),EunoraTheme.sand,EunoraTheme.foam],startPoint:.top,endPoint:.bottom))
            .overlay(alignment:.bottom) { OceanWaves(colors:[EunoraTheme.foam,EunoraTheme.sky,EunoraTheme.steel]).frame(height:110).allowsHitTesting(false) }
            .task(id:day) { await loadQuests() }
            .onChange(of:scenePhase) { _,phase in if phase == .active { day=DailyRotation.today() } }
    }
    private func loadQuests() async {
        struct Extra:Decodable { let id:Int; let category:String; let body:String; let xp:Int; let starts_on:String; let ends_on:String? }
        let catalog=WebCatalog.shared.categories
        categories=catalog.map { ($0,DailyRotation.pick($0.quests,category:$0.id,day:day)) }
        do {
            let data=try await EunoraService.shared.request("/rest/v1/daily_quests?select=id,category,body,xp,starts_on,ends_on&order=id.asc")
            let extra=try JSONDecoder().decode([Extra].self,from:data)
            guard !Task.isCancelled else { return }
            categories=catalog.map { category in
                let active=extra.filter { $0.category == category.id && $0.starts_on <= day && ($0.ends_on == nil || $0.ends_on! > day) }
                let pool=category.quests+active.map { WebQuest(id:"d\($0.id)",text:$0.body,xp:$0.xp) }
                return (category,DailyRotation.pick(pool,category:category.id,day:day))
            }
        } catch { /* Keep the bundled rotation when offline, as the Web does. */ }
    }
}

struct VoyageAheadView: View {
    var viewportHeight:CGFloat=844
    var body: some View {
        VStack(spacing:32) {
            SectionHeading(eyebrow:"Your voyage ahead",title:"Your dream shore is waiting.",emphasis:"And it's a beautiful place to be.",detail:"Anorexia is not a choice or a phase. It is a serious illness that affects your mind, body, and spirit. If you are struggling, you are not alone, and you are not broken. You are sailing through one of the hardest storms there is.")
            ForEach([("Wave","Millions","of young people live with an eating disorder. You are not alone"),("Anchor","Treatable","with the right support, full recovery is possible"),("Sunset","Right now","is the right time to reach out")],id:\.0) { asset,title,detail in
                VStack(spacing:14) { WebArtwork(name:asset,width:100,height:100); Text(LocalizedStringKey(title)).font(EunoraTheme.display(26)); Text(detail).font(EunoraTheme.body(14)).lineSpacing(6) }.multilineTextAlignment(.center).frame(maxWidth:.infinity).padding(.horizontal,20).padding(.vertical,26).background(.white,in:RoundedRectangle(cornerRadius:16))
            }
            Text("You do not have to have everything figured out to ask for help. You just have to take the next small step. There are people waiting to sail alongside you.").font(EunoraTheme.body(16)).lineSpacing(7).multilineTextAlignment(.center)
        }.padding(EunoraTheme.pageInset).padding(.vertical,96).frame(maxWidth:.infinity).background(RainView(viewportHeight:viewportHeight)).background(LinearGradient(colors:[Color(hex:0xDBDED9),EunoraTheme.sky,Color(hex:0xDADED9)],startPoint:.top,endPoint:.bottom))
            .overlay(alignment:.bottom) { OceanWaves(colors:[Color(hex:0x3A6272),Color(hex:0x4A7282),Color(hex:0x5A8292)]).frame(height:110).allowsHitTesting(false) }
    }
}

struct ShoreView: View {
    let onGo:(String)->Void
    var body: some View {
        VStack(spacing:24) {
            WebArtwork(name:"Sun",width:100,height:100)
            Text("There's a bright and beautiful place waiting for you.").font(EunoraTheme.display(34)).multilineTextAlignment(.center)
            Text("Others have reached it. You can too.").font(EunoraTheme.body())
            Button("Read survivor letters") { onGo("letters") }.buttonStyle(WebButtonStyle())
            Button("Join your crew") { onGo("chat") }.buttonStyle(WebButtonStyle(secondary:true))
            Button("Get help now") { onGo("lighthouse") }.buttonStyle(WebButtonStyle(secondary:true))
        }.padding(EunoraTheme.pageInset).padding(.vertical,100).frame(maxWidth:.infinity).background(EunoraTheme.sky)
    }
}
