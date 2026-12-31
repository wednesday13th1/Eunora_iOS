import SwiftUI

struct BonusChallenge:Decodable,Identifiable {
    let id:String
    let body:String
    var translations:[String:String]? = nil
    static let bundled:[BonusChallenge] = BundleData.load("bonus")
}
struct BonusQuestView:View {
    @Environment(\.locale) private var locale
    @Environment(\.eunoraMotionActive) private var motionActive
    @Environment(\.scenePhase) private var scenePhase
    @State private var visible=false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var challenges:[BonusChallenge] = BonusChallenge.bundled
    @State private var selected:BonusChallenge?
    @State private var phase="idle"
    @State private var spin=0.0
    @State private var color=Color(hex:0xF4A6A0)
    @State private var task:Task<Void,Never>?
    @State private var started:Date = .now
    @State private var droppedAt=Date.now
    var body:some View {
        VStack(spacing:28) {
            ZStack {
                WebArtwork(name:"gumball-base",width:190,height:266)
                TimelineView(.animation(minimumInterval:1/60,paused:phase != "rolling" || reduceMotion || !visible || !motionActive || scenePhase != .active)) { context in
                    GumballContents(time:phase == "rolling" && !reduceMotion ? context.date.timeIntervalSince(started) : nil)
                        .frame(width:190,height:266)
                }
                WebArtwork(name:"gumball-dial",width:190,height:266)
                    .rotationEffect(.degrees(spin),anchor:UnitPoint(x:0.5,y:228/280))
                Button(action:roll) { Color.clear.frame(width:44,height:44) }.offset(y:83).accessibilityLabel("Turn the handle")
                if phase == "dropped" {
                    Button { withAnimation(reduceMotion ? nil : .easeOut(duration:0.5)) { phase="opened" } } label: {
                        TimelineView(.animation(minimumInterval:1/60,paused:reduceMotion || !visible || !motionActive || scenePhase != .active)) { timeline in
                            let p=timeline.date.timeIntervalSince(droppedAt).truncatingRemainder(dividingBy:1.3)/1.3
                            let glow=reduceMotion ? 0 : WebMotion.easeInOut(p < 0.5 ? p*2 : (1-p)*2)
                            Circle().fill(color).overlay(Circle().stroke(EunoraTheme.navy.opacity(0.25),lineWidth:1.425)).overlay(Circle().fill(.white.opacity(0.6)).frame(width:6.46,height:6.46).offset(x:-3.8,y:-3.8)).frame(width:22.8,height:22.8).shadow(color:EunoraTheme.gold.opacity(0.95*glow),radius:7*glow).frame(width:44,height:44)
                        }
                    }.offset(y:113).accessibilityLabel("Tap your gumball to open it!").transition(.offset(y:-34).combined(with:.opacity))
                }
                if phase == "opened" { GumballSpark().fill(Color(hex:0xE0B85A)).frame(width:20.9,height:20.9).offset(y:112.1).transition(.scale(scale:0.6).combined(with:.opacity)) }
            }.frame(width:190,height:266)
            VStack(alignment:.leading,spacing:14) {
                Text("EPIC QUEST — Bonus Challenge").font(EunoraTheme.body(16,weight:.bold)).foregroundStyle(Color(hex:0x5A4020))
                if phase == "opened",let selected {
                    HStack(alignment:.top,spacing:14) {
                    VStack(alignment:.leading,spacing:4) {
                        Text("YOUR BONUS QUEST").font(EunoraTheme.body(12,weight:.bold)).foregroundStyle(EunoraTheme.gold)
                        WebText(selected.translations?[locale.language.languageCode?.identifier ?? "en"] ?? selected.body,size:15,lineHeight:23.25)
                    };WebArtwork(name:"icon-trophy",width:44,height:44)
                    }.padding(.horizontal,18).padding(.vertical,16).background(.white.opacity(0.75),in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(color,lineWidth:2))
                        .transition(.offset(y:10).combined(with:.opacity))
                } else { Text(phase == "rolling" ? "Rolling…" : phase == "dropped" ? "Tap your gumball to open it!" : "Turn the handle to roll a bonus quest!").font(EunoraTheme.body(15)) }
                if phase != "dropped" {
                    Button(phase == "opened" ? "Roll again" : phase == "rolling" ? "Rolling…" : "Turn the handle",action:roll).buttonStyle(WebButtonStyle(size:14,horizontal:22,vertical:11)).disabled(phase == "rolling")
                }
                Text("Just for fun. Try it if it feels good, and skip it if it doesn’t.").font(EunoraTheme.body(12)).foregroundStyle(Color(hex:0x8A7A60))
            }
        }.padding(.horizontal,28).padding(.vertical,24).frame(maxWidth:.infinity)
            .background(LinearGradient(colors:[EunoraTheme.gold.opacity(0.1),Color(hex:0x9A703C).opacity(0.07)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:20))
            .overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.gold.opacity(0.3),lineWidth:1.5))
            .onScrollVisibilityChange(threshold:0.01) { visible=$0 }
            .task {
                struct Row:Decodable { let id:Int;let body:String;let translations:[String:String]? }
                guard let data=try? await EunoraService.shared.request("/rest/v1/bonus_challenges?select=id,body,translations&active=eq.true&order=id.asc"),let rows=try? JSONDecoder().decode([Row].self,from:data),!rows.isEmpty,!Task.isCancelled else { return }
                challenges=rows.map{BonusChallenge(id:String($0.id),body:$0.body,translations:$0.translations)}
            }
            .onDisappear { task?.cancel(); if phase == "rolling" { phase="idle"; spin=0 } }
    }
    private func roll() {
        guard phase != "rolling",let next=challenges.filter({ $0.id != selected?.id }).randomElement() ?? challenges.first else { return }
        selected=next
        color=[Color(hex:0xF4A6A0),Color(hex:0xF6D88A),Color(hex:0xA8D5C0),Color(hex:0xA9C6E0),Color(hex:0xCDB8E6),Color(hex:0xF7C59F)].randomElement()!
        phase="rolling"; started = .now
        withAnimation(reduceMotion ? nil : .easeInOut(duration:1.2)) { spin += 360 }
        task=Task { @MainActor in
            do { try await Task.sleep(for:.milliseconds(reduceMotion ? 0 : 1300)) } catch { return }
            withAnimation(reduceMotion ? nil : .timingCurve(0.3,1.4,0.5,1,duration:0.75)) { droppedAt = .now;phase="dropped" }
        }
    }
}

/// One Canvas clock for all fifteen balls, preserving each source CSS delay.
private struct GumballContents:View {
    let time:Double?
    private static let positions:[CGPoint]=[.init(x:70,y:130),.init(x:90,y:133),.init(x:110,y:133),.init(x:130,y:130),.init(x:60,y:111),.init(x:80,y:112),.init(x:100,y:113),.init(x:120,y:112),.init(x:140,y:111),.init(x:70,y:92),.init(x:90,y:93),.init(x:110,y:93),.init(x:130,y:92),.init(x:88,y:73),.init(x:112,y:73)]
    private static let colors:[Color]=[0xF4A6A0,0xF6D88A,0xA8D5C0,0xA9C6E0,0xCDB8E6,0xF7C59F].map{Color(hex:$0)}
    private static let jig:[CGPoint]=[.zero,.init(x:2,y:-5),.init(x:-2,y:-1),.init(x:1,y:-6),.zero]
    var body:some View {
        Canvas { context,size in
            context.scaleBy(x:size.width/200,y:size.height/280)
            context.clip(to:Path(ellipseIn:CGRect(x:40,y:28,width:120,height:120)))
            for (index,point) in Self.positions.enumerated() {
                var position=point
                if let time,time >= Double(index%5)*0.06 {
                    let p=(time-Double(index%5)*0.06).truncatingRemainder(dividingBy:0.32)/0.32*4
                    let i=min(3,Int(p)),q=WebMotion.easeInOut(p-Double(i))
                    position.x += Self.jig[i].x+(Self.jig[i+1].x-Self.jig[i].x)*q
                    position.y += Self.jig[i].y+(Self.jig[i+1].y-Self.jig[i].y)*q
                }
                let circle=Path(ellipseIn:CGRect(x:position.x-11,y:position.y-11,width:22,height:22))
                context.fill(circle,with:.color(Self.colors[index%6]))
                context.stroke(circle,with:.color(EunoraTheme.navy.opacity(0.18)),lineWidth:1.2)
                context.fill(Path(ellipseIn:CGRect(x:position.x-6.5,y:position.y-7,width:6,height:6)),with:.color(.white.opacity(0.55)))
            }
            // The globe highlight is above the moving contents in the Web SVG.
            var shine=Path();shine.move(to:CGPoint(x:58,y:70));shine.addQuadCurve(to:CGPoint(x:86,y:36),control:CGPoint(x:62,y:46))
            context.stroke(shine,with:.color(.white.opacity(0.85)),style:StrokeStyle(lineWidth:5,lineCap:.round))
        }.allowsHitTesting(false).accessibilityHidden(true)
    }
}

private struct GumballSpark:Shape {
    func path(in rect:CGRect)->Path {
        let points:[CGPoint]=[.init(x:11,y:0),.init(x:14,y:8),.init(x:22,y:11),.init(x:14,y:14),.init(x:11,y:22),.init(x:8,y:14),.init(x:0,y:11),.init(x:8,y:8)]
        var path=Path();path.addLines(points.map{CGPoint(x:$0.x*rect.width/22,y:$0.y*rect.height/22)});path.closeSubpath();return path
    }
}
