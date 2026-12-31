import SwiftUI

// The Web's six fish and ten bubbles share a single drawing timeline per visible section.
struct OceanLifeView:View {
    var commentOnly=false
    private struct Fish { let color:UInt32; let size:Double; let top:Double; let duration:Double; let delay:Double; let reverse:Bool }
    private static let fish = [Fish(color:0x7A9AB0,size:30,top:0.22,duration:28,delay:0,reverse:false),Fish(color:0x8A9A80,size:22,top:0.55,duration:22,delay:6,reverse:true),Fish(color:0x9A8070,size:26,top:0.38,duration:35,delay:12,reverse:false),Fish(color:0x8A7A9A,size:20,top:0.72,duration:19,delay:3,reverse:true),Fish(color:0x6A8A9A,size:32,top:0.16,duration:40,delay:18,reverse:true),Fish(color:0x9A9070,size:20,top:0.8,duration:26,delay:9,reverse:false)]
    private static let commentFish=[Fish(color:0x7A9AB0,size:22,top:0.78,duration:30,delay:0,reverse:false),Fish(color:0x8A9A80,size:18,top:0.86,duration:24,delay:8,reverse:true)]
    private struct Bubble { let left:Double; let size:Double; let delay:Double; let duration:Double }
    private static let bubbles = (0..<10).map { Bubble(left:Double(4+$0*9)/100,size:Double.random(in:5...14),delay:Double($0)*0.75,duration:Double.random(in:4...8)) }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.eunoraMotionActive) private var motionActive
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.eunoraMotionTime) private var captureTime
    @State private var visible=false
    @State private var started=Date.now
    var body:some View {
        TimelineView(.animation(minimumInterval:1/60,paused:reduceMotion || !motionActive || !visible || scenePhase != .active)) { timeline in
            let time=captureTime ?? (reduceMotion ? 0 : timeline.date.timeIntervalSince(started))
            Canvas { context,size in
                for fish in (commentOnly ? Self.commentFish : Self.fish) {
                    let phase=(max(0,time-fish.delay).truncatingRemainder(dividingBy:fish.duration))/fish.duration
                    var draw=context
                    let waiting=time<fish.delay
                    draw.opacity=waiting ? 1 : phase < 0.04 ? phase/0.04 : phase > 0.96 ? (1-phase)/0.04 : 1
                    let x=waiting ? 0 : fish.reverse ? size.width+140-phase*(size.width+280) : -140+phase*(size.width+280)
                    draw.translateBy(x:x,y:size.height*fish.top)
                    if waiting && fish.reverse {draw.translateBy(x:fish.size,y:0);draw.scaleBy(x:-1,y:1)}
                    draw.scaleBy(x:fish.size/60,y:fish.size/60)
                    var tail=Path(); tail.move(to:CGPoint(x:42,y:18)); tail.addCurve(to:CGPoint(x:58,y:18),control1:CGPoint(x:42,y:18),control2:CGPoint(x:56,y:10)); tail.addCurve(to:CGPoint(x:42,y:18),control1:CGPoint(x:56,y:26),control2:CGPoint(x:42,y:18)); tail.closeSubpath()
                    draw.fill(tail,with:.color(Color(hex:fish.color).opacity(0.85)))
                    draw.fill(Path(ellipseIn:CGRect(x:2,y:6,width:44,height:24)),with:.color(Color(hex:fish.color).opacity(0.85)))
                    draw.fill(Path(ellipseIn:CGRect(x:6.5,y:10.5,width:7,height:7)),with:.color(.white.opacity(0.9)))
                    draw.fill(Path(ellipseIn:CGRect(x:7.2,y:11.2,width:3.6,height:3.6)),with:.color(EunoraTheme.navy))
                }
                for bubble in (commentOnly ? [] : Self.bubbles) {
                    let raw=max(0,time-bubble.delay).truncatingRemainder(dividingBy:bubble.duration)/bubble.duration
                    let phase=WebMotion.bezier(raw,0,0,0.58,1)
                    let diameter=bubble.size*(1+phase*0.5)
                    let rect=CGRect(x:size.width*bubble.left-(diameter-bubble.size)/2,y:size.height-16-bubble.size-(diameter-bubble.size)/2-phase*90,width:diameter,height:diameter)
                    context.opacity=reduceMotion ? 0.3 : time<bubble.delay ? 1 : (1-phase)*0.7
                    context.fill(Path(ellipseIn:rect),with:.radialGradient(Gradient(colors:[.white.opacity(0.75),EunoraTheme.sky.opacity(0.25)]),center:CGPoint(x:rect.minX+diameter*0.35,y:rect.minY+diameter*0.35),startRadius:0,endRadius:diameter))
                    context.stroke(Path(ellipseIn:rect),with:.color(EunoraTheme.sky.opacity(0.5)),lineWidth:1)
                }
            }
        }.onScrollVisibilityChange(threshold:0.01) { visible=$0 }.onDisappear { visible=false }.allowsHitTesting(false).accessibilityHidden(true).clipped()
    }
}
