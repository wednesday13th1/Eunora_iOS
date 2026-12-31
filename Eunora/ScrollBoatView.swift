import SwiftUI
import Observation

@Observable final class VoyageScrollState {
    var progress:CGFloat=0
    var scrolled=false
    var activeSection="hero"
}
struct VoyageScrollSample:Equatable {
    let progress:CGFloat
    let scrolled:Bool
}

/// Matches fx.tsx ScrollBoat. Only this small view observes the continuous progress.
struct ScrollBoatView:View {
    let state:VoyageScrollState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.eunoraMotionActive) private var active
    @Environment(\.scenePhase) private var scenePhase
    @State private var started=Date.now
    var body:some View {
        if !reduceMotion {
            GeometryReader { geometry in
                TimelineView(.animation(minimumInterval:1/60,paused:!active || scenePhase != .active)) { timeline in
                    let t=timeline.date.timeIntervalSince(started).truncatingRemainder(dividingBy:3.2)/3.2
                    let q=WebMotion.easeInOut(t < 0.5 ? t*2 : (1-t)*2)
                    ZStack(alignment:.topLeading) {
                        Rectangle().fill(LinearGradient(colors:[EunoraTheme.steel.opacity(0),Color(hex:0x7A9AB0).opacity(0.55)],startPoint:.leading,endPoint:.trailing))
                            .frame(width:geometry.size.width*state.progress,height:2)
                        Canvas { context,size in
                            context.scaleBy(x:size.width/34,y:size.height/26)
                            var sail=Path();sail.move(to:CGPoint(x:16,y:2));sail.addLines([CGPoint(x:16,y:16),CGPoint(x:5,y:16)]);sail.closeSubpath()
                            context.fill(sail,with:.color(.white));context.stroke(sail,with:.color(Color(hex:0x7A9AB0)),style:StrokeStyle(lineWidth:1.2,lineJoin:.round))
                            var gold=Path();gold.move(to:CGPoint(x:18,y:5));gold.addLines([CGPoint(x:18,y:16),CGPoint(x:28,y:16)]);gold.closeSubpath()
                            context.fill(gold,with:.color(Color(hex:0xF0E0A0)));context.stroke(gold,with:.color(EunoraTheme.gold),style:StrokeStyle(lineWidth:1.2,lineJoin:.round))
                            var hull=Path();hull.move(to:CGPoint(x:3,y:18));hull.addLines([CGPoint(x:31,y:18),CGPoint(x:27,y:24),CGPoint(x:8,y:24)]);hull.closeSubpath()
                            context.fill(hull,with:.color(Color(hex:0x7A9AB0)))
                        }.frame(width:28,height:21).rotationEffect(.degrees(-3+6*q),anchor:UnitPoint(x:0.5,y:0.9))
                            .offset(x:state.progress*(geometry.size.width-28),y:-20+2.5*q)
                    }
                }
            }.frame(height:0).allowsHitTesting(false).accessibilityHidden(true)
        }
    }
}

enum WebMotion {
    /// CSS cubic-bezier(.42,0,.58,1), evaluated by time rather than sine approximation.
    static func easeInOut(_ x:Double)->Double { bezier(x,0.42,0,0.58,1) }
    static func bezier(_ x:Double,_ x1:Double,_ y1:Double,_ x2:Double,_ y2:Double)->Double {
        let x=min(1,max(0,x));var lo=0.0,hi=1.0,t=x
        for _ in 0..<12 {
            let v=3*(1-t)*(1-t)*t*x1+3*(1-t)*t*t*x2+t*t*t
            if v < x { lo=t } else { hi=t };t=(lo+hi)/2
        }
        return 3*(1-t)*(1-t)*t*y1+3*(1-t)*t*t*y2+t*t*t
    }
}

@Observable final class VoyageLayout {
    var top:[String:CGFloat]=[:]
    var safeTop:CGFloat=0
}
struct VoyageSectionPosition:ViewModifier {
    let id:String
    let layout:VoyageLayout
    func body(content:Content)->some View {
        content.onGeometryChange(for:CGFloat.self) { $0.frame(in:.named("voyage-content")).minY } action:{ value in
            if layout.top[id] != value { layout.top[id]=value }
        }
    }
}
