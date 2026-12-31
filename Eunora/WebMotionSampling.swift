import SwiftUI
import QuartzCore

struct WebMotionFrame:Sendable {
    var x:Double=0
    var y:Double=0
    var angle:Double=0
    var scale:Double=1
    var opacity:Double=1
    var perspective:Double=0
    var radius:Double=20
    var radiusFraction:Double=0
}
enum WebMotionSampling {
    private static let cork:[(Double,WebMotionFrame)]=[
        (0,.init()),(0.15,.init(y:-14,angle:-10)),(0.45,.init(x:0.4,y:-62,angle:-24,opacity:0.9)),(0.75,.init(x:1.6,y:-100,angle:12,opacity:0.4)),(1,.init(x:2.8,y:-148,angle:38,opacity:0))]
    private static let shake:[(Double,WebMotionFrame)]=[(0,.init()),(0.2,.init(x:-3,angle:-3.5)),(0.4,.init(x:3,angle:3)),(0.6,.init(x:-2,angle:-2)),(0.8,.init(x:2,angle:2)),(1,.init())]
    private static let unfurl:[(Double,WebMotionFrame)]=[
        (0,.init(angle:84,scale:0.04,opacity:0,perspective:700,radius:0,radiusFraction:0.5)),
        (0.25,.init(angle:50,scale:0.28,opacity:0.7,perspective:500,radius:0,radiusFraction:0.4)),
        (0.6,.init(angle:14,scale:0.74,opacity:1,perspective:240,radius:24)),
        (0.85,.init(angle:3,scale:0.94,opacity:1,perspective:80,radius:21.5)),
        (1,.init())]
    static func cork(at seconds:Double)->WebMotionFrame { sample(cork,seconds/0.65,curve:(0.45,0.05,0.55,0.95)) }
    static func shake(at seconds:Double)->WebMotionFrame { sample(shake,seconds/0.5,curve:(0.42,0,0.58,1)) }
    static func letter(at seconds:Double)->WebMotionFrame { sample(unfurl,(seconds-0.04)/0.9,curve:(0.34,1.1,0.64,1)) }
    private static func sample(_ frames:[(Double,WebMotionFrame)],_ p:Double,curve:(Double,Double,Double,Double))->WebMotionFrame {
        guard p > 0 else { return frames[0].1 };guard p < 1 else { return frames[frames.count-1].1 }
        let i=(1..<frames.count).first{p <= frames[$0].0}!
        let (t0,a)=frames[i-1],(t1,b)=frames[i]
        let q=WebMotion.bezier((p-t0)/(t1-t0),curve.0,curve.1,curve.2,curve.3)
        func mix(_ a:Double,_ b:Double)->Double { a+(b-a)*q }
        return WebMotionFrame(x:mix(a.x,b.x),y:mix(a.y,b.y),angle:mix(a.angle,b.angle),scale:mix(a.scale,b.scale),opacity:mix(a.opacity,b.opacity),perspective:mix(a.perspective,b.perspective),radius:mix(a.radius,b.radius),radiusFraction:mix(a.radiusFraction,b.radiusFraction))
    }
}
struct WebLetterProjection:GeometryEffect {
    let frame:WebMotionFrame
    func effectValue(size:CGSize)->ProjectionTransform {
        var transform=CATransform3DIdentity
        if frame.perspective > 0 { transform.m34 = -1/frame.perspective }
        transform=CATransform3DRotate(transform,frame.angle * .pi/180,1,0,0)
        transform=CATransform3DScale(transform,1,frame.scale,1)
        return ProjectionTransform(CGAffineTransform(translationX:-size.width/2,y:0))
            .concatenating(ProjectionTransform(transform))
            .concatenating(ProjectionTransform(CGAffineTransform(translationX:size.width/2,y:0)))
    }
}
