import SwiftUI

struct BonusChallenge:Decodable,Identifiable {
    let id:String
    let body:String
    static let bundled:[BonusChallenge] = BundleData.load("bonus")
}
struct BonusQuestView:View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var challenges:[BonusChallenge] = BonusChallenge.bundled
    @State private var selected:BonusChallenge?
    @State private var phase="idle"
    @State private var spin=0.0
    @State private var color=Color(hex:0xF4A6A0)
    @State private var task:Task<Void,Never>?
    @State private var started:Date = .now
    var body:some View {
        VStack(spacing:28) {
            ZStack {
                WebArtwork(name:"gumball-base",width:190,height:266)
                TimelineView(.animation(minimumInterval:1/60,paused:phase != "rolling" || reduceMotion)) { context in
                    let time=context.date.timeIntervalSince(started)
                    WebArtwork(name:"gumball-balls",width:190,height:266)
                        .offset(x:phase == "rolling" && !reduceMotion ? sin(time * .pi * 6.25)*2 : 0,y:phase == "rolling" && !reduceMotion ? -abs(sin(time * .pi * 6.25))*6 : 0)
                }
                WebArtwork(name:"gumball-dial",width:190,height:266)
                    .rotationEffect(.degrees(spin),anchor:UnitPoint(x:0.5,y:228/280))
                Button(action:roll) { Color.clear.frame(width:44,height:44) }.offset(y:83).accessibilityLabel("Turn the handle")
                if phase == "dropped" {
                    Button { withAnimation(reduceMotion ? nil : .easeOut(duration:0.5)) { phase="opened" } } label: {
                        Circle().fill(color).overlay(Circle().stroke(EunoraTheme.navy.opacity(0.25),lineWidth:1.5)).overlay(Circle().fill(.white.opacity(0.6)).frame(width:6,height:6).offset(x:-4,y:-4)).frame(width:24,height:24).frame(width:44,height:44)
                    }.offset(y:113).accessibilityLabel("Tap your gumball to open it!").transition(.offset(y:-34).combined(with:.opacity))
                }
            }.frame(width:190,height:266)
            VStack(alignment:.leading,spacing:14) {
                Text("EPIC QUEST — Bonus Challenge").font(EunoraTheme.body(16,weight:.bold)).foregroundStyle(Color(hex:0x5A4020))
                if phase == "opened",let selected {
                    VStack(alignment:.leading,spacing:8) {
                        Text("YOUR BONUS QUEST").font(EunoraTheme.body(12,weight:.bold)).foregroundStyle(EunoraTheme.gold)
                        Text(selected.body).font(EunoraTheme.body(15)).lineSpacing(7)
                    }.padding(18).background(.white.opacity(0.75),in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(color,lineWidth:2))
                        .transition(.offset(y:10).combined(with:.opacity))
                } else { Text(phase == "rolling" ? "Rolling…" : phase == "dropped" ? "Tap your gumball to open it!" : "Turn the handle to roll a bonus quest!").font(EunoraTheme.body(15)) }
                if phase != "dropped" {
                    Button(phase == "opened" ? "Roll again" : phase == "rolling" ? "Rolling…" : "Turn the handle",action:roll).buttonStyle(WebButtonStyle()).disabled(phase == "rolling")
                }
                Text("Just for fun. Try it if it feels good, and skip it if it doesn’t.").font(EunoraTheme.body(12)).foregroundStyle(Color(hex:0x8A7A60))
            }
        }.padding(.horizontal,28).padding(.vertical,24).frame(maxWidth:.infinity)
            .background(LinearGradient(colors:[EunoraTheme.gold.opacity(0.1),Color(hex:0x9A703C).opacity(0.07)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:20))
            .overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.gold.opacity(0.3),lineWidth:1.5))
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
            withAnimation(reduceMotion ? nil : .timingCurve(0.3,1.4,0.5,1,duration:0.75)) { phase="dropped" }
        }
    }
}
