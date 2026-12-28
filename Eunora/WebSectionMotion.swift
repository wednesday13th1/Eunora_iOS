import SwiftUI

struct StickyWebSection:ViewModifier {
    let viewportHeight:CGFloat
    var finalSection=false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content:Content)->some View {
        let motionReduced=reduceMotion
        return content.visualEffect { view,geometry in
            let rect=geometry.frame(in:.named("voyage"))
            let stickyTop=min(0,viewportHeight-rect.height)
            let pinned=max(0,stickyTop-rect.minY)
            let progress=min(1,max(0,(viewportHeight-rect.maxY)/max(1,viewportHeight)))
            return view
                .scaleEffect(motionReduced ? 1 : 1-(finalSection ? 0.12 : 0.05)*progress,anchor:.bottom)
                .brightness(motionReduced ? 0 : -(finalSection ? 0.08 : 0.18)*progress)
                .opacity(!motionReduced && progress >= 1 && !finalSection ? 0 : 1)
                .offset(y:motionReduced ? 0 : pinned)
        }
    }
}

struct WebPageWipe:ViewModifier {
    let id:String
    let target:String?
    let progress:CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content:Content)->some View {
        let motionReduced=reduceMotion
        return content.opacity(motionReduced || target == nil || target == id ? 1 : 0)
            .clipShape(DiagonalReveal(progress:motionReduced || target != id ? 1 : progress))
    }
}
private struct DiagonalReveal:Shape {
    var progress:CGFloat
    var animatableData:CGFloat { get { progress } set { progress=newValue } }
    func path(in rect:CGRect)->Path {
        if progress >= 1 { return Path(rect) }
        var path=Path()
        path.move(to:.zero)
        path.addLine(to:CGPoint(x:rect.width*2.6*progress,y:0))
        path.addLine(to:CGPoint(x:0,y:rect.height*2.6*progress))
        path.closeSubpath()
        return path
    }
}

struct WebCardMotion:ViewModifier {
    var index=0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content:Content)->some View {
        let motionReduced=reduceMotion
        return content.scrollTransition(.animated(.timingCurve(0.22,1,0.36,1,duration:0.9).delay(Double(min(index,8))*0.12)).threshold(.visible(0.15)),axis:.vertical) { view,phase in
            view.opacity(motionReduced || phase.isIdentity ? 1 : 0)
                .offset(y:motionReduced || phase.isIdentity ? 0 : 70)
                .scaleEffect(motionReduced || phase.isIdentity ? 1 : 0.92)
        }
    }
}
struct WebHeadingMotion:ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content:Content)->some View {
        let motionReduced=reduceMotion
        return content.scrollTransition(.animated(.timingCurve(0.16,1,0.3,1,duration:1.5)).threshold(.visible(0.2)),axis:.vertical) { view,phase in
            view.opacity(motionReduced || phase.isIdentity ? 1 : 0)
                .offset(y:motionReduced || phase.isIdentity ? 0 : 27)
                .blur(radius:motionReduced || phase.isIdentity ? 0 : 10)
        }
    }
}
