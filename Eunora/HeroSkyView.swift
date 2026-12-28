import SwiftUI

struct HeroSkyView:View {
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
                let time=reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                ZStack(alignment:.topLeading) {
                    Canvas { context,size in
                        for star in Self.stars {
                            let phase=(sin((time-star.delay)*2 * .pi/star.duration)+1)/2
                            let scale=0.8+phase*0.4
                            let rect=CGRect(x:star.x*size.width,y:star.y*size.height,width:star.size*scale,height:star.size*scale)
                            context.fill(Path(ellipseIn:rect),with:.color(.white.opacity(0.2+phase*0.8)))
                        }
                    }
                    Circle().fill(Color(hex:0xF8F3EE).opacity(0.88)).frame(width:52,height:52)
                        .shadow(color:Color(hex:0xF8F3EE).opacity(0.28),radius:19)
                        .position(x:geo.size.width-154,y:98)
                    ForEach(0..<3) { index in
                        let drift=reduceMotion ? 0 : sin((time-Double(index)*2) * .pi/6)*18
                        Capsule().fill(EunoraTheme.sky.opacity(0.22))
                            .frame(width:[220.0,300,180][index],height:[60.0,80,55][index]).blur(radius:22)
                            .position(x:[geo.size.width*0.12+110,geo.size.width*0.36+150,geo.size.width*0.82-90][index]+drift,y:[110.0,148,89.5][index])
                    }
                }
            }
        }.onScrollVisibilityChange(threshold:0.01) { visible=$0 }.onDisappear { visible=false }.accessibilityHidden(true).allowsHitTesting(false)
    }
}
