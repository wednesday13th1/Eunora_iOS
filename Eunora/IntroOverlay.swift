import SwiftUI

struct IntroOverlay:View {
    let onGrow:()->Void
    let onComplete:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var started:Date?
    var body:some View {
        TimelineView(.animation(minimumInterval:1/60,paused:started == nil || reduceMotion || scenePhase != .active)) { timeline in
            let elapsed=started.map{max(0,timeline.date.timeIntervalSince($0))} ?? 0
            let anchor=WebMotion.bezier(elapsed/0.9,0.22,1,0.36,1)
            let fade=WebMotion.bezier((elapsed-1.7)/0.6,0.4,0,0.2,1)
            GeometryReader { geometry in
                let size=max(40,min(64,geometry.size.width*0.08))
                VStack(spacing:14) {
                    ZStack {
                        ForEach(0..<4) { segment in
                            let progress=WebMotion.easeInOut((elapsed-[0.1,0.3,0.7,0.5][segment])/[0.6,0.6,0.4,0.8][segment])
                            IntroAnchor(segment:segment).trim(from:0,to:progress)
                                // SVG viewBox 32×36 is rendered at 64×72: stroke scales too.
                                .stroke(EunoraTheme.navy,style:StrokeStyle(lineWidth:4,lineCap:.round,lineJoin:.round))
                        }
                    }.frame(width:64,height:72).offset(y:-22*(1-anchor)).opacity(anchor)
                    HStack(spacing:0) {
                        ForEach(Array("Eunora".enumerated()),id:\.offset) { index,letter in
                            let progress=WebMotion.bezier((elapsed-0.7-Double(index)*0.07)/0.8,0.22,1,0.36,1)
                            Text(String(letter)).font(EunoraTheme.display(size)).tracking(size*0.04).frame(height:size*1.5)
                                .offset(y:26*(1-progress)).opacity(progress).blur(radius:6*(1-progress))
                        }
                    }
                    Text("STILL SAILING").font(EunoraTheme.body(12,weight:.bold)).tracking(3.6).foregroundStyle(EunoraTheme.deep).frame(height:18)
                        .opacity(0.7*WebMotion.easeInOut((elapsed-1.2)/0.8))
                }.foregroundStyle(EunoraTheme.navy).scaleEffect(1-0.15*fade).offset(y:-10*fade).opacity(1-fade)
                    .frame(width:geometry.size.width,height:geometry.size.height)
            }
        }.ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true).task {
            guard !reduceMotion else { onComplete();return }
            do {
                // Begin after the initial layout commit; delayed implicit animations
                // otherwise lose their initial values during the full page's first layout.
                try await Task.sleep(for:.milliseconds(16))
                started = .now
                try await Task.sleep(for:.milliseconds(1700))
                onGrow()
                try await Task.sleep(for:.milliseconds(1800))
                onComplete()
            } catch { }
        }
    }
}

struct IntroHeroMask:ViewModifier {
    let active:Bool
    let revealed:Bool
    let progress:CGFloat
    func body(content:Content)->some View {
        content.clipShape(IntroFrame(active:active,revealed:revealed,progress:progress))
    }
}
private struct IntroFrame:Shape {
    let active:Bool
    let revealed:Bool
    var progress:CGFloat
    var animatableData:CGFloat { get { progress } set { progress=newValue } }
    func path(in rect:CGRect)->Path {
        guard active else { return Path(rect) }
        guard revealed else { return Path() }
        let frame=rect.insetBy(dx:rect.width*0.16*(1-progress),dy:rect.height*0.24*(1-progress))
        return Path(roundedRect:frame,cornerRadius:32*(1-progress))
    }
}
private struct IntroAnchor:Shape {
    let segment:Int
    func path(in rect:CGRect)->Path {
        var p=Path()
        switch segment {
        case 0: p=Path(ellipseIn:CGRect(x:12.8,y:2.8,width:6.4,height:6.4))
        case 1: p.move(to:CGPoint(x:16,y:9.2));p.addLine(to:CGPoint(x:16,y:32))
        case 2: p.move(to:CGPoint(x:10,y:15));p.addLine(to:CGPoint(x:22,y:15))
        default:
            p.move(to:CGPoint(x:4,y:24));p.addCurve(to:CGPoint(x:16,y:33),control1:CGPoint(x:4,y:30),control2:CGPoint(x:9,y:33));p.addCurve(to:CGPoint(x:28,y:24),control1:CGPoint(x:23,y:33),control2:CGPoint(x:28,y:30))
            p.move(to:CGPoint(x:4,y:24));p.addLine(to:CGPoint(x:7,y:26.5));p.move(to:CGPoint(x:28,y:24));p.addLine(to:CGPoint(x:25,y:26.5))
        }
        return p.applying(CGAffineTransform(scaleX:rect.width/32,y:rect.height/36))
    }
}
