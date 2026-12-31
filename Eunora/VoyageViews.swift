import SwiftUI

struct HeroView: View {
    let height: CGFloat
    var introPlays=false
    let onEnter: () -> Void
    @State private var eyebrowVisible=false
    @State private var titleVisible=false
    @State private var bodyVisible=false
    @State private var scrollOffset:CGFloat=0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        ZStack(alignment:.bottom) {
            LinearGradient(stops:[.init(color:EunoraTheme.foam,location:0),.init(color:Color(hex:0xA8C8DD),location:0.24),.init(color:Color(hex:0xB8CEDD),location:0.52),.init(color:EunoraTheme.sky,location:0.76),.init(color:EunoraTheme.foam,location:1)],startPoint:.top,endPoint:.bottom)
            HeroSkyView(scroll:scrollOffset)
            VStack(spacing: 0) {
                WebText("YOUR JOURNEY. YOUR PACE. YOUR DESTINATION.",size:12,lineHeight:18,bold:true,color:0xFFFFFF,opacity:0.85,tracking:2.64,centered:true).textCase(.uppercase).padding(.bottom,16).opacity(!introPlays || reduceMotion || eyebrowVisible ? 1 : 0).offset(y:!introPlays || reduceMotion || eyebrowVisible ? 0 : 40)
                WebText(runs:[WebTextRun(text:"Chart your course to",color:0xFFFFFF),WebTextRun(text:" "),WebTextRun(text:"brighter waters.",italic:true,color:0xF0E0A0)],size:40,lineHeight:46).padding(.bottom,24).opacity(!introPlays || reduceMotion || titleVisible ? 1 : 0).offset(y:!introPlays || reduceMotion || titleVisible ? 0 : 40)
                WebText("A safe haven for teens navigating anorexia and recovery. Choose your favorite destination, read warm letters from survivors, join your crew, find your lighthouse, and sail towards what makes you feel whole.",size:18,lineHeight:31.5,color:0xFFFFFF,opacity:0.85,centered:true).frame(maxWidth:480).padding(.bottom,40).opacity(!introPlays || reduceMotion || bodyVisible ? 1 : 0).offset(y:!introPlays || reduceMotion || bodyVisible ? 0 : 40)
                Button(action:onEnter) {
                    HStack(spacing:8) { WebArtwork(name:"Anchor",width:29,height:18); Text("Begin the Journey") }
                        .font(EunoraTheme.body(16,weight:.bold)).tracking(0.8).foregroundStyle(.white).frame(height:24).padding(.horizontal,41).padding(.vertical,17)
                        .background(.white.opacity(0.26),in:Capsule()).overlay(Capsule().stroke(.white.opacity(0.5)))
                }.buttonStyle(.plain).accessibilityIdentifier("begin-journey")
            }.foregroundStyle(.white.opacity(0.85)).multilineTextAlignment(.center).fixedSize(horizontal:false,vertical:true).padding(.horizontal,EunoraTheme.pageInset)
                .frame(maxWidth:680).frame(maxWidth:.infinity,maxHeight:.infinity)
                .offset(y:reduceMotion ? 0 : min(scrollOffset,600)*0.15)
                .opacity(reduceMotion ? 1 : 1-min(scrollOffset,600)/600*0.55)
            OceanWaves().frame(height:130).allowsHitTesting(false)
        }.frame(minHeight:height)
            .onGeometryChange(for:CGFloat.self) { min(900,max(0,-$0.frame(in:.named("voyage")).minY)) } action:{ scrollOffset=$0 }
            .task {
                guard introPlays,!reduceMotion else { return }
                do { try await Task.sleep(for:.milliseconds(2400)) } catch { return }
                withAnimation(.timingCurve(0.22,1,0.36,1,duration:1.1)) { eyebrowVisible=true }
                do { try await Task.sleep(for:.milliseconds(300)) } catch { return }
                withAnimation(.timingCurve(0.22,1,0.36,1,duration:1.1)) { titleVisible=true }
                do { try await Task.sleep(for:.milliseconds(300)) } catch { return }
                withAnimation(.timingCurve(0.22,1,0.36,1,duration:1.1)) { bodyVisible=true }
            }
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
    @Environment(\.eunoraMotionTime) private var captureTime
    @State private var started=Date.now
    @State private var visible = false
    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval:1/60, paused:reduceMotion || !visible || !motionActive || scenePhase != .active)) { context in
                let time = captureTime ?? (reduceMotion ? 0 : context.date.timeIntervalSince(started))
                ZStack(alignment:.bottom) {
                    ForEach(0..<3) { index in
                        let duration = [10.0,14,18][index]
                        let phase = time.truncatingRemainder(dividingBy:duration)/duration
                        let layerHeight=(geo.size.height * [1,0.75,0.55][index]).rounded()
                        // The source SVGs are block elements stacked vertically in a 200%-wide layer.
                        // Their intrinsic aspect ratio, rather than the layer height, determines amplitude.
                        VStack(spacing:0) {
                            WaveShape(variant:index).fill(colors[index].opacity([0.5,0.65,0.9][index])).frame(width:geo.size.width*2,height:geo.size.width*2/15)
                            WaveShape(variant:index).fill(colors[index].opacity([0.5,0.65,0.9][index])).frame(width:geo.size.width*2,height:geo.size.width*2/15)
                        }.frame(width:geo.size.width*2,height:layerHeight,alignment:.topLeading)
                            .offset(x:-geo.size.width * (index == 1 ? 1-phase : phase),y:geo.size.height-layerHeight)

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
            VStack(spacing:0) {
            SectionHeading(eyebrow:"Where are you sailing?",title:"Choose your",emphasis:"destination",detail:"Recovery is a journey toward somewhere beautiful. Pick the place that calls to your heart.",eyebrowColor:0x4A6A82)
                VisitorNote(text:"Create a free account to choose your destination and set sail. You can look at every place first!",onLogin:onLogin).padding(.bottom,32)
            }
            LazyVGrid(columns:[GridItem(.adaptive(minimum:188),spacing:14)],spacing:14) {
                ForEach(WebCatalog.shared.destinations) { destination in
                    Button(action:onLogin) {
                        VStack(spacing:0) {
                            WebArtwork(name:destination.asset,width:92,height:82).padding(.bottom,12)
                            Text(LocalizedStringKey(destination.label)).font(EunoraTheme.body(15,weight:.bold)).padding(.bottom,6)
                            WebText(destination.tagline,size:13,lineHeight:20.15,color:0x6A8A98,centered:true)
                        }.multilineTextAlignment(.center).frame(maxWidth:.infinity).padding(.horizontal,18).padding(.vertical,22)
                            .background(Color(hex:0xF8F3EE).opacity(0.75),in:RoundedRectangle(cornerRadius:20))
                            .overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.steel.opacity(0.18),lineWidth:2))
                    }.buttonStyle(.plain)
                }
            }
        }.padding(.horizontal,EunoraTheme.pageInset).padding(.top,EunoraTheme.sectionTop).padding(.bottom,EunoraTheme.sectionBottom).frame(maxWidth:.infinity)
            .background(OceanLifeView())
            .background(LinearGradient(stops:[.init(color:EunoraTheme.foam,location:0),.init(color:EunoraTheme.sky,location:0.55),.init(color:EunoraTheme.steel,location:1)],startPoint:.top,endPoint:.bottom))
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
        VStack(spacing:0) {
            SectionHeading(eyebrow:"Ship's quest log",title:"Daily",emphasis:"Voyage Tasks",detail:"Small acts of self-care are how you sail towards your destination. Each task earns XP, which also become Gold Anchors to spend on your sailor and cabin.",eyebrowColor:0x5A7A82,emphasisColor:0x7A6A5A).padding(.bottom,36)
            VisitorNote(text:"Create a free account to tick off tasks, earn XP and save your progress. You can look around as much as you like!",onLogin:onLogin).padding(.bottom,32)
            VStack(alignment:.leading,spacing:12) {
                HStack(spacing:10) {
                    WebArtwork(name:EunoraTheme.rank(account.profile?.total_xp ?? 0).asset,width:60,height:60)
                    VStack(alignment:.leading,spacing:0) {
                        Text(LocalizedStringKey(EunoraTheme.rank(account.profile?.total_xp ?? 0).name)).font(EunoraTheme.body(16,weight:.bold))
                        Text("\(account.profile?.total_xp ?? 0) / 4,000 XP · \(account.profile?.total_xp ?? 0) Gold Anchors").font(EunoraTheme.body(12)).foregroundStyle(EunoraTheme.muted).fixedSize(horizontal:true,vertical:false)
                    }
                }
                HStack {
                    ForEach(0..<4,id:\.self) { index in
                        WebArtwork(name:["Wave","Anchor","Compass","Hat"][index],width:index==3 ? 30 : 35,height:20)
                            .opacity((account.profile?.total_xp ?? 0) >= [200,1000,2200,4000][index] ? 1 : 0.22)
                        if index<3 { Spacer(minLength:0) }
                    }
                }
                GeometryReader { geometry in
                    Capsule().fill(EunoraTheme.steel.opacity(0.2))
                        .overlay(alignment:.leading) { Capsule().fill(EunoraTheme.primaryGradient).frame(width:geometry.size.width*min(1,CGFloat(account.profile?.total_xp ?? 0)/4000)) }
                }.frame(height:10)

            }.padding(.horizontal,28).padding(.vertical,20).frame(maxWidth:480)
                .background(.white.opacity(0.7),in:RoundedRectangle(cornerRadius:20))
                .overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.steel.opacity(0.25),lineWidth:1.5)).padding(.bottom,52)
            LazyVStack(spacing:20) {
                ForEach(Array(categories.enumerated()),id:\.element.0.id) { index,pair in
                    let category=pair.0,quests=pair.1,color=EunoraTheme.questColor(pair.0.id)
                    VStack(alignment:.leading,spacing:0) {
                        HStack(spacing:10) {
                            WebArtwork(name:category.asset,width:category.id == "wave" ? 70 : category.id == "harbor" || category.id == "treasure" ? 30 : 60,height:30)
                            VStack(alignment:.leading,spacing:0) {
                                Text(LocalizedStringKey(category.label)).font(EunoraTheme.body(15,weight:.bold))
                                WebText(category.detail,size:12,lineHeight:18,color:0x6A8A98)
                            }
                        }.padding(.bottom,6)
                        RoundedRectangle(cornerRadius:2).fill(color.opacity(34/255)).frame(height:2).padding(.bottom,16)
                        ForEach(quests) { quest in
                            Button(action:onLogin) {
                                HStack(alignment:.top,spacing:12) {
                                    RoundedRectangle(cornerRadius:8).stroke(color.opacity(80/255),lineWidth:2).frame(width:24,height:24).padding(.top,1)
                                    VStack(alignment:.leading,spacing:3) {
                                        WebText(quest.text,size:14,lineHeight:21)
                                        HStack(spacing:4) { Text("+\(quest.xp) XP · +\(quest.xp) Gold Anchors").font(EunoraTheme.body(11,weight:.bold));WebArtwork(name:"icon-anchor",width:14,height:14) }.foregroundStyle(color)
                                    }.frame(maxWidth:.infinity,alignment:.leading)
                                }.padding(.vertical,14).padding(.horizontal,16).frame(maxWidth:.infinity,alignment:.leading).contentShape(RoundedRectangle(cornerRadius:14))
                            }.buttonStyle(.plain)
                        }
                    }.padding(24).background(.white.opacity(0.72),in:RoundedRectangle(cornerRadius:20))
                        .overlay(RoundedRectangle(cornerRadius:20).stroke(color.opacity(40/255),lineWidth:1.5)).modifier(WebCardMotion(index:index))
                }
            }
            BonusQuestView().padding(.top,28)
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
    private static let stats=[("Wave","Millions","of young people live with an eating disorder. You are not alone"),("Anchor","Treatable","with the right support, full recovery is possible"),("Sunset","Right now","is the right time to reach out")]
    var body:some View {
        VStack(alignment:.leading,spacing:0) {
            WebText("YOUR VOYAGE AHEAD",size:12,lineHeight:18,bold:true,color:0x9AB3CA,tracking:2.4).padding(.bottom,16)
            WebText(runs:[.init(text:"Your dream shore is waiting.\n",color:0x5A7A92),.init(text:"And it's a beautiful place to be.",italic:true,color:0xFFFFFF)],size:30,lineHeight:36,centered:false).padding(.bottom,24)
            WebText("Anorexia is not a choice or a phase. It is a serious illness that affects your mind, body, and spirit. If you are struggling, you are not alone, and you are not broken. You are sailing through one of the hardest storms there is.",size:17,lineHeight:30.6,color:0x5A7A92).frame(maxWidth:600,alignment:.leading).padding(.bottom,56)
            LazyVGrid(columns:[GridItem(.adaptive(minimum:200),spacing:20)],spacing:20) {
                ForEach(Self.stats,id:\.0) { asset,title,detail in
                    VStack(spacing:0) {
                        WebArtwork(name:asset,width:100,height:100,mode:.fill).padding(.bottom,8)
                        WebText(title,size:28,lineHeight:42,serif:true,bold:true,color:0xB8892B,centered:true).padding(.bottom,8)
                        WebText(detail,size:14,lineHeight:21,color:0x5F7F92,centered:true)
                    }.padding(.horizontal,20).padding(.vertical,26).frame(maxWidth:.infinity).background(.white,in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(EunoraTheme.sky.opacity(0.18),lineWidth:1)).modifier(WebCardMotion())
                }
            }.padding(.bottom,52)
            WebText(runs:[.init(text:"You do not have to have everything figured out to ask for help. You just have to take the next small step. There are people waiting to sail alongside you. ❤︎",italic:true,color:0x5A7A92)],size:16,lineHeight:29.6,serif:false,centered:false,heading:false)
                .padding(.horizontal,28).padding(.vertical,22).frame(maxWidth:.infinity,alignment:.leading).background(EunoraTheme.sky.opacity(0.07),in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(EunoraTheme.sky.opacity(0.18),lineWidth:1)).overlay(alignment:.leading) { Rectangle().fill(EunoraTheme.steel).frame(width:3).padding(.vertical,8) }
        }.frame(maxWidth:820).padding(.horizontal,24).padding(.vertical,120).frame(maxWidth:.infinity).background(RainView(viewportHeight:viewportHeight)).background(LinearGradient(stops:[.init(color:Color(hex:0xDBDED9),location:0),.init(color:EunoraTheme.sky,location:0.45),.init(color:Color(hex:0xDADED9),location:1)],startPoint:.top,endPoint:.bottom))
            .overlay(alignment:.bottom) { OceanWaves(colors:[Color(hex:0x3A6272),Color(hex:0x4A7282),Color(hex:0x5A8292)]).frame(height:110).allowsHitTesting(false) }
    }
}

struct ShoreView: View {
    let onGo:(String)->Void
    var body:some View {
        VStack(spacing:0) {
            WebArtwork(name:"Sun",width:150,height:80,mode:nil).padding(.bottom,20)
            WebText(runs:[.init(text:"There's a "),.init(text:"bright and beautiful",italic:true,color:0x5A7A92),.init(text:" place waiting for you.")],size:30,lineHeight:36).padding(.bottom,20)
            WebText("Others have reached it. You can too.",size:17,lineHeight:30.6,color:0x6A8A98,centered:true).padding(.bottom,48)
            WebFlowLayout(gap:16,centered:true) {
                Button("Read survivor letters") { onGo("letters") }.buttonStyle(WebButtonStyle(size:15,horizontal:30,vertical:14))
                Button("Join your crew") { onGo("chat") }.buttonStyle(WebButtonStyle(secondary:true,size:15,horizontal:30,vertical:14))
                Button("Get help now") { onGo("lighthouse") }.font(EunoraTheme.body(15,weight:.bold)).foregroundStyle(Color(hex:0x7A5020)).padding(.horizontal,30).padding(.vertical,14).background(EunoraTheme.gold.opacity(0.1),in:Capsule()).overlay(Capsule().stroke(EunoraTheme.gold.opacity(0.3),lineWidth:1.5)).frame(minHeight:44)
            }
        }.frame(maxWidth:680).padding(.horizontal,24).padding(.top,100).padding(.bottom,80).frame(maxWidth:.infinity).background(OceanLifeView()).background(LinearGradient(stops:[.init(color:EunoraTheme.steel,location:0),.init(color:EunoraTheme.sky,location:0.35),.init(color:EunoraTheme.foam,location:0.7),.init(color:Color(hex:0xF8F3EE),location:1)],startPoint:.top,endPoint:.bottom))
    }
}
