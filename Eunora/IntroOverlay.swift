import SwiftUI

struct IntroOverlay:View {
    let onGrow:()->Void
    let onComplete:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn=false
    @State private var growing=false
    var body:some View {
        GeometryReader { geometry in
            ZStack {
                VStack(spacing:14) {
                    IntroAnchor().trim(from:0,to:drawn ? 1 : 0).stroke(EunoraTheme.navy,style:StrokeStyle(lineWidth:2,lineCap:.round,lineJoin:.round))
                        .frame(width:64,height:72).offset(y:drawn ? 0 : -22).opacity(drawn ? 1 : 0)
                        .animation(.timingCurve(0.22,1,0.36,1,duration:0.9),value:drawn)
                    HStack(spacing:0) {
                        ForEach(Array("Eunora".enumerated()),id:\.offset) { index,letter in
                            Text(String(letter)).font(EunoraTheme.display(max(40,min(64,geometry.size.width*0.08)))).tracking(1.6)
                                .offset(y:drawn ? 0 : 26).opacity(drawn ? 1 : 0).blur(radius:drawn ? 0 : 6)
                                .animation(.timingCurve(0.22,1,0.36,1,duration:0.8).delay(0.7+Double(index)*0.07),value:drawn)
                        }
                    }
                    Text("STILL SAILING").font(EunoraTheme.body(12,weight:.bold)).tracking(3.6).foregroundStyle(EunoraTheme.deep)
                        .opacity(drawn ? 0.7 : 0).animation(.easeInOut(duration:0.8).delay(1.2),value:drawn)
                }.foregroundStyle(EunoraTheme.navy).scaleEffect(growing ? 0.85 : 1).offset(y:growing ? -10 : 0).opacity(growing ? 0 : 1)
                    .animation(.timingCurve(0.4,0,0.2,1,duration:0.6),value:growing)
            }.frame(width:geometry.size.width,height:geometry.size.height).contentShape(Rectangle()).onTapGesture(perform:onComplete)
        }.ignoresSafeArea().accessibilityHidden(true).task {
            guard !reduceMotion else { onComplete(); return }
            drawn=true
            do {
                try await Task.sleep(for:.milliseconds(1700))
                growing=true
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
    func path(in rect:CGRect)->Path {
        var p=Path(ellipseIn:CGRect(x:12.8,y:2.8,width:6.4,height:6.4))
        p.move(to:CGPoint(x:16,y:9.2)); p.addLine(to:CGPoint(x:16,y:32))
        p.move(to:CGPoint(x:10,y:15)); p.addLine(to:CGPoint(x:22,y:15))
        p.move(to:CGPoint(x:4,y:24)); p.addCurve(to:CGPoint(x:16,y:33),control1:CGPoint(x:4,y:30),control2:CGPoint(x:9,y:33)); p.addCurve(to:CGPoint(x:28,y:24),control1:CGPoint(x:23,y:33),control2:CGPoint(x:28,y:30))
        p.move(to:CGPoint(x:4,y:24)); p.addLine(to:CGPoint(x:7,y:26.5)); p.move(to:CGPoint(x:28,y:24)); p.addLine(to:CGPoint(x:25,y:26.5))
        return p.applying(CGAffineTransform(scaleX:rect.width/32,y:rect.height/36))
    }
}
