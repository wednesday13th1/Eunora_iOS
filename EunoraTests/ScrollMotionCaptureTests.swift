#if PARITY_CAPTURE && canImport(UIKit)
import XCTest
import SwiftUI
import UIKit
import WebKit
import Observation
@testable import Eunora

@MainActor @Observable private final class CapturedScroll { var y:CGFloat=0 }
private struct HeroScrollCapture:View {
    let size:CGSize
    let target:CGFloat
    let account:AccountStore
    let measurement:CapturedScroll
    @State private var position=ScrollPosition(y:0)
    var body:some View {
        ScrollView {
            VStack(spacing:0) {
                HeroView(height:size.height,onEnter:{}).modifier(StickyWebSection(viewportHeight:size.height))
                DestinationView(account:account,onLogin:{}).modifier(IncomingStackSection(viewportHeight:size.height))
            }
        }.coordinateSpace(name:"voyage").scrollEdgeEffectHidden().scrollPosition($position).ignoresSafeArea()
            .onScrollGeometryChange(for:CGFloat.self) { max(0,$0.contentOffset.y+$0.contentInsets.top) } action:{measurement.y=$1}
            .task(id:target) { await Task.yield();position.scrollTo(y:target) }
    }
}
@MainActor final class ScrollMotionCaptureTests:XCTestCase {
    private let sizes:[CGSize]=[.init(width:375,height:667),.init(width:375,height:812),.init(width:390,height:844),.init(width:393,height:852),.init(width:402,height:874),.init(width:430,height:932),.init(width:440,height:956)]
    func testNativeFiveHeroScrollProgressSamples() async throws {
        EunoraTheme.registerFonts()
        let scene=try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap{$0 as? UIWindowScene}.first)
        let previous=scene.windows.first{$0.isKeyWindow};defer{previous?.makeKey()}
        let account=AccountStore()
        var positions:[[String:Any]]=[]
        for size in sizes {
            let measurement=CapturedScroll()
            func content(_ offset:CGFloat)->some View {
                HeroScrollCapture(size:size,target:offset,account:account,measurement:measurement)
                    .frame(width:size.width,height:size.height).environment(\.locale,Locale(identifier:"en"))
                    .environment(\.eunoraMotionActive,false).environment(\.eunoraMotionTime,0)
                    .font(EunoraTheme.body()).foregroundStyle(EunoraTheme.navy).background(EunoraTheme.foam).ignoresSafeArea()
            }
            let host=UIHostingController(rootView:content(0));host.safeAreaRegions=[]
            let window=UIWindow(windowScene:scene),container=UIViewController();window.rootViewController=container;window.makeKeyAndVisible()
            container.addChild(host);container.view.addSubview(host.view);host.didMove(toParent:container)
            host.view.translatesAutoresizingMaskIntoConstraints=false
            NSLayoutConstraint.activate([host.view.leadingAnchor.constraint(equalTo:container.view.leadingAnchor),host.view.topAnchor.constraint(equalTo:container.view.topAnchor),host.view.widthAnchor.constraint(equalToConstant:size.width),host.view.heightAnchor.constraint(equalToConstant:size.height)])
            container.view.layoutIfNeeded()
            for (index,p) in [CGFloat(0),0.25,0.5,0.75,1,0.75,0.5,0.25,0].enumerated() {
                host.rootView=content(p*size.height);host.view.layoutIfNeeded()
                try await Task.sleep(for:.milliseconds(1500))
                XCTAssertEqual(measurement.y,p*size.height,accuracy:1)
                positions.append(["viewport":["width":size.width,"height":size.height],"progress":p,"direction":index<5 ? "forward" : "reverse","actualScrollY":measurement.y])
                let image=UIGraphicsImageRenderer(size:size).image{_ in host.view.drawHierarchy(in:CGRect(origin:.zero,size:size),afterScreenUpdates:true)}
                let a=XCTAttachment(image:image);a.name="motion__ios-scroll-\(index<5 ? "forward" : "reverse")-\(Int(p*100))__\(Int(size.width))x\(Int(size.height))";a.lifetime = .keepAlways;add(a)
            }
            window.isHidden=true
        }
        let a=XCTAttachment(data:try JSONSerialization.data(withJSONObject:positions,options:[.prettyPrinted,.sortedKeys]),uniformTypeIdentifier:"public.json");a.name="native-scroll-progress-measurements";a.lifetime = .keepAlways;add(a)
    }
    func testWebFiveHeroScrollProgressSamples() async throws {
        let scene=try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap{$0 as? UIWindowScene}.first)
        let previous=scene.windows.first{$0.isKeyWindow};defer{previous?.makeKey()}
        let config=WKWebViewConfiguration();config.websiteDataStore = .nonPersistent();config.defaultWebpagePreferences.preferredContentMode = .mobile
        let web=WKWebView(frame:.zero,configuration:config);web.scrollView.contentInsetAdjustmentBehavior = .never
        let container=UIViewController();container.view.addSubview(web)
        let window=UIWindow(windowScene:scene);window.rootViewController=container;window.makeKeyAndVisible()
        var data:[[String:Any]]=[]
        for size in sizes {
            web.frame=CGRect(origin:.zero,size:size);web.load(URLRequest(url:URL(string:"https://eunora-frontend.edococo4.workers.dev/")!))
            for _ in 0..<150 {
                if (try? await web.evaluateJavaScript("document.readyState==='complete' && !!document.getElementById('hero')")) as? Bool == true {break}
                try await Task.sleep(for:.milliseconds(100))
            }
            try await Task.sleep(for:.seconds(4))
            _=try await web.evaluateJavaScript("document.getAnimations().filter(a=>a.effect?.getTiming().iterations===Infinity).forEach(a=>{a.pause();a.currentTime=0})")
            for (index,p) in [0.0,0.25,0.5,0.75,1,0.75,0.5,0.25,0].enumerated() {
                _=try await web.evaluateJavaScript("window.scrollTo({top:innerHeight*\(p),behavior:'instant'})")
                try await Task.sleep(for:.milliseconds(2100))
                let row=try await web.evaluateJavaScript("(()=>{const e=document.getElementById('hero'),r=e.getBoundingClientRect();return {viewport:{width:innerWidth,height:innerHeight},scrollY,progress:\(p),direction:'\(index<5 ? "forward" : "reverse")',heroRect:r.toJSON(),heroTransform:getComputedStyle(e).transform,heroFilter:getComputedStyle(e).filter}})()") as? [String:Any] ?? [:]
                data.append(row)
                let a=XCTAttachment(image:try await web.takeSnapshot(configuration:nil));a.name="motion__web-scroll-\(index<5 ? "forward" : "reverse")-\(Int(p*100))__\(Int(size.width))x\(Int(size.height))";a.lifetime = .keepAlways;add(a)
            }
        }
        let a=XCTAttachment(data:try JSONSerialization.data(withJSONObject:data,options:[.prettyPrinted,.sortedKeys]),uniformTypeIdentifier:"public.json");a.name="web-scroll-progress-measurements";a.lifetime = .keepAlways;add(a);window.isHidden=true
    }
}
#endif
