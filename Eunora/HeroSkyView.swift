import SwiftUI

struct HeroSkyView:View {
    var scroll:CGFloat=0
    @Environment(\.eunoraMotionTime) private var captureTime
    @State private var started=Date.now
    private struct Star { let x:Double; let y:Double; let size:Double; let delay:Double; let duration:Double }
    // Allocate once, using the Web ranges. No random work or allocation in body/timeline frames.
    private static let stars:[Star] = (0..<36).map { _ in Star(x:Double.random(in:0...1),y:Double.random(in:0...0.55),size:Double.random(in:0.5...2.5),delay:Double.random(in:0...4),duration:Double.random(in:2...5)) }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.eunoraMotionActive) private var motionActive
    @Environment(\.scenePhase) private var scenePhase
    @State private var visible=false
    var body:some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval:1/60,paused:reduceMotion || !visible || !motionActive || scenePhase != .active)) { timeline in
                let time=captureTime ?? (reduceMotion ? 0 : timeline.date.timeIntervalSince(started))
                ZStack(alignment:.topLeading) {
                    Canvas { context,size in
                        for star in Self.stars {
                            let p=max(0,time-star.delay).truncatingRemainder(dividingBy:star.duration)/star.duration
                            let phase=WebMotion.easeInOut(p < 0.5 ? p*2 : (1-p)*2)
                            let waiting=time<star.delay,scale=waiting ? 1 : 0.8+phase*0.4
                            let diameter=star.size*scale
                            let rect=CGRect(x:star.x*size.width+(star.size-diameter)/2,y:star.y*size.height+(star.size-diameter)/2,width:diameter,height:diameter)
                            context.fill(Path(ellipseIn:rect),with:.color(.white.opacity(waiting ? 1 : 0.2+phase*0.8)))
                        }
                    }
                    Circle().fill(Color(hex:0xF8F3EE).opacity(0.88)).frame(width:52,height:52)
                        .background { Circle().fill(Color(hex:0xF8F3EE).opacity(0.28)).frame(width:80,height:80).blur(radius:19) }
                        .position(x:geo.size.width-154,y:98+(reduceMotion ? 0 : scroll*0.12))
                    ForEach(0..<3) { index in
                        let p=max(0,time-Double(index)*2).truncatingRemainder(dividingBy:8)/8
                        let waiting=time<Double(index)*2
                        let drift=reduceMotion || waiting ? 0 : -18+36*WebMotion.easeInOut(p < 0.5 ? p*2 : (1-p)*2)
                        Capsule().fill(EunoraTheme.sky.opacity(0.22))
                            .frame(width:[220.0,300,180][index],height:[60.0,80,55][index]).blur(radius:22).opacity(reduceMotion || waiting ? 1 : 0.5+0.3*WebMotion.easeInOut(p < 0.5 ? p*2 : (1-p)*2))
                            .position(x:[geo.size.width*0.12+110,geo.size.width*0.36+150,geo.size.width*0.82-90][index]+drift,y:[110.0,148,89.5][index]+(reduceMotion ? 0 : scroll*0.2))
                    }
                    JellyDecoration(color:EunoraTheme.sky,size:38,time:time,reduced:reduceMotion)
                        .opacity(0.35).position(x:geo.size.width*0.11+19,y:geo.size.height*0.62-26.6+(reduceMotion ? 0 : scroll*0.5))
                    JellyDecoration(color:EunoraTheme.foam,size:30,time:time,reduced:reduceMotion)
                        .opacity(0.28).position(x:geo.size.width*0.85-15,y:geo.size.height*0.56-21+(reduceMotion ? 0 : scroll*0.5))
                }
            }
        }.onScrollVisibilityChange(threshold:0.01) { visible=$0 }.onDisappear { visible=false }.accessibilityHidden(true).allowsHitTesting(false)
    }
}

private struct JellyDecoration:View {
    let color:Color
    let size:CGFloat
    let time:Double
    let reduced:Bool
    private var transform:(y:Double,scale:Double) {
        guard !reduced else { return (0,1) }
        let p=time.truncatingRemainder(dividingBy:2.8)/2.8
        if p < 0.45 { let q=WebMotion.easeInOut(p/0.45);return (-18*q,1+0.08*q) }
        if p < 0.65 { let q=WebMotion.easeInOut((p-0.45)/0.2);return (-18+6*q,1.08-0.15*q) }
        let q=WebMotion.easeInOut((p-0.65)/0.35);return (-12+12*q,0.93+0.07*q)
    }
    var body:some View {
        Canvas { context,canvas in
            context.scaleBy(x:canvas.width/50,y:canvas.height/70)
            let cap=Path(ellipseIn:CGRect(x:5,y:2,width:40,height:36))
            context.fill(cap,with:.color(color.opacity(0.55)));context.fill(cap,with:.color(.white.opacity(0.1)))
            for (i,x) in [10.0,17,25,33,40].enumerated() {
                var tentacle=Path();tentacle.move(to:CGPoint(x:x,y:36))
                tentacle.addQuadCurve(to:CGPoint(x:x+(i%2==1 ? -1 : 1),y:60+Double(i)*2),control:CGPoint(x:x+(i%2==1 ? 2 : -2),y:50+Double(i)*3))
                context.stroke(tentacle,with:.color(color.opacity(0.45)),style:StrokeStyle(lineWidth:1.5,lineCap:.round))
            }
        }.frame(width:size,height:size*1.4).scaleEffect(y:transform.scale).offset(y:transform.y)
    }
}

/// Public Notebook/Comment decorations from App.tsx. Side-only ships and jellies
/// are hidden by the source's <=900px media query on every requested iPhone size.
struct SectionSkyView:View {
    enum Kind { case notebook,comment }
    let kind:Kind
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.eunoraMotionActive) private var active
    @Environment(\.scenePhase) private var scene
    @State private var visible=false
    @State private var started=Date.now
    private struct Cloud { let top:CGFloat;let left:CGFloat?;let right:CGFloat?;let width:CGFloat;let height:CGFloat;let delay:Double }
    private static let notebook=[Cloud(top:46,left:0.08,right:nil,width:240,height:60,delay:0),Cloud(top:90,left:0.6,right:nil,width:300,height:70,delay:2),Cloud(top:30,left:nil,right:0.06,width:190,height:55,delay:4)]
    private static let comment=[Cloud(top:60,left:0.1,right:nil,width:220,height:55,delay:0),Cloud(top:30,left:0.42,right:nil,width:260,height:60,delay:3)]
    var body:some View {
        GeometryReader { geometry in
            TimelineView(.animation(minimumInterval:1/60,paused:reduced || !active || !visible || scene != .active)) { timeline in
                let time=timeline.date.timeIntervalSince(started)
                ZStack(alignment:.topLeading) {
                    if kind == .comment {
                        Circle().fill(Color(hex:0xF0C878).opacity(0.55)).frame(width:64,height:64)
                            .background{Circle().fill(Color(hex:0xF0C878).opacity(0.25)).frame(width:108,height:108).blur(radius:25)}
                            .position(x:geometry.size.width*0.9-32,y:68)
                    }
                    ForEach(Array((kind == .notebook ? Self.notebook : Self.comment).enumerated()),id:\.offset) { _,cloud in
                        let p=max(0,time-cloud.delay).truncatingRemainder(dividingBy:8)/8
                        let q=WebMotion.easeInOut(p < 0.5 ? p*2 : (1-p)*2)
                        let waiting=reduced || time<cloud.delay
                        Capsule().fill(EunoraTheme.sky.opacity(0.5)).frame(width:cloud.width,height:cloud.height).blur(radius:20)
                            .opacity(waiting ? 1 : 0.5+0.3*q)
                            .position(x:(cloud.left.map{geometry.size.width*$0+cloud.width/2} ?? (geometry.size.width*(1-(cloud.right ?? 0))-cloud.width/2))+(waiting ? 0 : -18+36*q),y:cloud.top+cloud.height/2)
                    }
                }
            }
        }.clipped().onScrollVisibilityChange(threshold:0.01){visible=$0}.onDisappear{visible=false}.allowsHitTesting(false).accessibilityHidden(true)
    }
}
