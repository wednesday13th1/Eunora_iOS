import SwiftUI

struct SeabedView:View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.eunoraMotionActive) private var motionActive
    @Environment(\.scenePhase) private var scenePhase
    @State private var visible=false
    @State private var started=Date.now
    private struct Item { let weed:Bool; let color:UInt32; let height:CGFloat; let width:CGFloat }
    private static let items=[Item(weed:true,color:0x5A7A6A,height:70,width:16),Item(weed:true,color:0x4A6878,height:50,width:16),Item(weed:false,color:0x9A7060,height:22,width:30),Item(weed:true,color:0x6A8A78,height:60,width:16),Item(weed:true,color:0x4A6870,height:80,width:16),Item(weed:true,color:0x5A7888,height:45,width:16),Item(weed:false,color:0x8A7050,height:19,width:26),Item(weed:true,color:0x4A6878,height:65,width:16),Item(weed:true,color:0x5A7A6A,height:55,width:16)]
    var body:some View {
        TimelineView(.animation(minimumInterval:1/60,paused:reduceMotion || !motionActive || !visible || scenePhase != .active)) { timeline in
            let time=reduceMotion ? 0 : timeline.date.timeIntervalSince(started)
            Canvas { context,size in
                var x:CGFloat=32
                for (index,item) in Self.items.enumerated() {
                    var layer=context
                    layer.translateBy(x:x+item.width/2,y:size.height-(item.weed ? 0 : 3))
                    let delay=item.weed ? 0 : Double(index)*0.3
                    let p=max(0,time-delay).truncatingRemainder(dividingBy:item.weed ? 2.8 : 3)/(item.weed ? 2.8 : 3)
                    let q=WebMotion.easeInOut(p < 0.5 ? p*2 : (1-p)*2)
                    let amplitude=item.weed ? 8.0 : 5.0
                    layer.rotate(by:.degrees(reduceMotion || time < delay ? 0 : -amplitude+2*amplitude*q))
                    layer.translateBy(x:-item.width/2,y:-item.height)
                    if item.weed {
                        layer.scaleBy(x:0.8,y:item.height/80)
                        var main=Path(); main.move(to:CGPoint(x:10,y:80)); main.addCurve(to:CGPoint(x:8,y:55),control1:CGPoint(x:10,y:80),control2:CGPoint(x:4,y:65)); main.addCurve(to:CGPoint(x:10,y:28),control1:CGPoint(x:12,y:45),control2:CGPoint(x:16,y:40)); main.addCurve(to:CGPoint(x:10,y:0),control1:CGPoint(x:4,y:16),control2:CGPoint(x:8,y:5))
                        layer.stroke(main,with:.color(Color(hex:item.color).opacity(0.65)),style:StrokeStyle(lineWidth:3,lineCap:.round))
                        var leaves=Path(); leaves.move(to:CGPoint(x:10,y:60)); leaves.addCurve(to:CGPoint(x:4,y:48),control1:CGPoint(x:10,y:60),control2:CGPoint(x:2,y:55)); leaves.move(to:CGPoint(x:10,y:40)); leaves.addCurve(to:CGPoint(x:16,y:28),control1:CGPoint(x:10,y:40),control2:CGPoint(x:18,y:35))
                        layer.stroke(leaves,with:.color(Color(hex:item.color).opacity(0.45)),style:StrokeStyle(lineWidth:2,lineCap:.round))
                    } else {
                        let w=item.width,h=item.height,k=0.5522847498
                        var coral=Path();coral.move(to:CGPoint(x:w/2,y:0))
                        coral.addCurve(to:CGPoint(x:w,y:h*0.6),control1:CGPoint(x:w/2+w/2*k,y:0),control2:CGPoint(x:w,y:h*0.6*(1-k)))
                        coral.addCurve(to:CGPoint(x:w/2,y:h),control1:CGPoint(x:w,y:h*0.6+h*0.4*k),control2:CGPoint(x:w/2+w/2*k,y:h))
                        coral.addCurve(to:CGPoint(x:0,y:h*0.6),control1:CGPoint(x:w/2-w/2*k,y:h),control2:CGPoint(x:0,y:h*0.6+h*0.4*k))
                        coral.addCurve(to:CGPoint(x:w/2,y:0),control1:CGPoint(x:0,y:h*0.6*(1-k)),control2:CGPoint(x:w/2-w/2*k,y:0));coral.closeSubpath()
                        layer.fill(coral,with:.linearGradient(Gradient(colors:[Color(hex:item.color),Color(hex:0xC8A860)]),startPoint:.zero,endPoint:CGPoint(x:item.width,y:item.height)))
                    }
                    x += item.width+10
                }
            }
        }.onScrollVisibilityChange(threshold:0.01) { visible=$0 }.onDisappear { visible=false }.allowsHitTesting(false).accessibilityHidden(true).clipped()
    }
}
struct RainView:View {
    let viewportHeight:CGFloat
    private struct Drop { let x:Double; let duration:Double; let delay:Double; let height:Double }
    private static let drops=(0..<22).map { _ in Drop(x:Double.random(in:0...1),duration:Double.random(in:0.65...1.45),delay:Double.random(in:0...2),height:Double.random(in:12...26)) }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.eunoraMotionActive) private var motionActive
    @Environment(\.scenePhase) private var scenePhase
    @State private var visible=false
    var body:some View {
        TimelineView(.animation(minimumInterval:1/60,paused:reduceMotion || !motionActive || !visible || scenePhase != .active)) { timeline in
            let time=timeline.date.timeIntervalSinceReferenceDate
            Canvas { context,size in
                guard !reduceMotion else { return }
                for drop in Self.drops {
                    let p=(time-drop.delay).truncatingRemainder(dividingBy:drop.duration)/drop.duration
                    let x=drop.x*size.width-p*15,y = -80+p*(viewportHeight+80)
                    context.opacity=(1-p)*0.45
                    let rect=CGRect(x:x,y:y,width:1.5,height:drop.height)
                    context.fill(Path(rect),with:.linearGradient(Gradient(colors:[.clear,EunoraTheme.steel.opacity(0.5)]),startPoint:rect.origin,endPoint:CGPoint(x:x,y:y+drop.height)))
                }
            }
        }.onScrollVisibilityChange(threshold:0.01) { visible=$0 }.onDisappear { visible=false }.allowsHitTesting(false).accessibilityHidden(true).clipped()
    }
}
