#if PARITY_CAPTURE && canImport(UIKit)
import XCTest
import SwiftUI
import UIKit
import WebKit
@testable import Eunora

/// Captures the production components, not an alternative application root.
/// Enable explicitly with OTHER_SWIFT_FLAGS='$(inherited) -D PARITY_CAPTURE'.
@MainActor final class VisualParityCaptureTests:XCTestCase {
    private let sizes:[CGSize]=[.init(width:375,height:667),.init(width:375,height:812),.init(width:390,height:844),.init(width:393,height:852),.init(width:402,height:874),.init(width:430,height:932),.init(width:440,height:956)]
    private let phase="after"

    func testCaptureNativePublicScreens() async throws { try await captureNative(onlyHero:false) }
    func testCaptureCrewStates() async throws { try await captureNative(onlyHero:false,onlyCrew:true) }
    func testHeroProbe() async throws { try await captureNative(onlyHero:true) }
    private func captureNative(onlyHero:Bool,onlyCrew:Bool=false) async throws {
        EunoraTheme.registerFonts()
        let account=AccountStore(),letters=LetterStore(),crew=CrewDraft()
        if !onlyHero { await letters.load();await crew.load() }
        let scene=try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap{$0 as? UIWindowScene}.first)
        let previous=scene.windows.first{$0.isKeyWindow}
        defer { previous?.makeKey() }
        var textRects:[[String:Any]]=[]
        for size in (onlyHero ? [sizes[0]] : sizes) {
            let lighthouse=LighthouseDraft()
            func panel(_ tab:String)->AnyView { let draft=LighthouseDraft();draft.tab=tab;return AnyView(LighthouseView(draft:draft)) }
            var screens:[(String,AnyView)]=[
                ("hero",AnyView(HeroView(height:size.height,onEnter:{}))),
                ("destination",AnyView(DestinationView(account:account,onLogin:{}))),
                ("quests",AnyView(QuestsView(account:account,onLogin:{}))),
                ("storm",AnyView(VoyageAheadView(viewportHeight:size.height))),
                ("letters",AnyView(LettersView(store:letters,viewport:size,onOpen:{_ in},onShelf:{},onLogin:{}))),
                ("chat",AnyView(CrewView(account:account,onLogin:{},draft:crew,viewportWidth:size.width))),
                ("sailor",AnyView(SailorView(account:account,onLogin:{},draft:SailorDraft()))),
                ("notebook",AnyView(VisitorNotebookView(onLogin:{}))),
                ("feedback",AnyView(CommentBoxView(onLogin:{}))),
                ("lighthouse",AnyView(LighthouseView(draft:lighthouse))),
                ("shore",AnyView(ShoreView{_ in})),
                ("login",AnyView(AuthenticationView(account:account,onClose:{}))),
                ("login-reason",AnyView(AuthenticationView(account:account,reason:"Create a free account to choose your destination and set sail.",onClose:{}))),
                ("signup",AnyView(AuthenticationView(account:account,initialMode:.join,onClose:{}))),
                ("recovery",AnyView(AuthenticationView(account:account,initialMode:.reset,onClose:{}))),
                ("menu",AnyView(MainMenuView(onGo:{_ in},onClose:{},onLogin:{}))),
                ("lighthouse-learn",panel("learn")),("lighthouse-quiz",panel("quiz")),("lighthouse-resources",panel("resources")),("lighthouse-family",panel("family")),
                ("shelf",AnyView(LetterShelfView(store:letters,onOpen:{_ in},onClose:{}))),
                ("letter-open",AnyView(LetterScrollView(letter:WebLetter.bundled[0],onClose:{}))),
                ("about",AnyView(InformationView(kind:"about",onClose:{}))),
                ("privacy",AnyView(InformationView(kind:"privacy",onClose:{}))),
                ("terms",AnyView(InformationView(kind:"terms",onClose:{}))),
                ("rules",AnyView(InformationView(kind:"rules",onClose:{})))
            ]
            if let room=crew.rooms.first {
                let preview=CrewDraft();preview.rooms=crew.rooms;preview.selected=room
                screens.append(("crew-preview",AnyView(CrewView(account:account,onLogin:{},draft:preview,viewportWidth:size.width))))
            }
            for (name,view) in screens where (!onlyHero || name == "hero") && (!onlyCrew || ["chat","crew-preview"].contains(name)) {
                let overlay=["login","login-reason","signup","recovery","menu","shelf","letter-open","about","privacy","terms","rules"].contains(name)
                let content=Group { if overlay { view } else { ScrollView { view }.scrollEdgeEffectHidden().coordinateSpace(name:"voyage") } }
                    .frame(width:size.width,height:size.height).environment(\.eunoraMotionActive,false)
                    .environment(\.locale,Locale(identifier:"en")).font(EunoraTheme.body()).foregroundStyle(EunoraTheme.navy)
                    .background(EunoraTheme.foam).ignoresSafeArea()
                let host=UIHostingController(rootView:content);host.safeAreaRegions=[]
                let window=UIWindow(windowScene:scene); window.frame=CGRect(origin:.zero,size:size)
                let container=UIViewController();window.rootViewController=container;window.makeKeyAndVisible()
                container.addChild(host);container.view.addSubview(host.view);host.didMove(toParent:container)
                host.view.translatesAutoresizingMaskIntoConstraints=false
                NSLayoutConstraint.activate([host.view.leadingAnchor.constraint(equalTo:container.view.leadingAnchor),host.view.topAnchor.constraint(equalTo:container.view.topAnchor),host.view.widthAnchor.constraint(equalToConstant:size.width),host.view.heightAnchor.constraint(equalToConstant:size.height)])
                container.view.setNeedsLayout();container.view.layoutIfNeeded()
                host.view.setNeedsLayout();host.view.layoutIfNeeded()
                try await Task.sleep(for:.milliseconds(name=="letter-open" ? 2000 : 700))
                let renderer=UIGraphicsImageRenderer(size:size)
                let image=renderer.image{_ in host.view.drawHierarchy(in:CGRect(origin:.zero,size:size),afterScreenUpdates:true)}
                keep(image,"ios-\(phase)__\(name)__\(Int(size.width))x\(Int(size.height))")
                func record(_ view:UIView) {
                    if let canvas=view as? WebTextCanvas {
                        let r=canvas.convert(canvas.bounds,to:host.view)
                        textRects.append(["screen":name,"viewport":["width":size.width,"height":size.height],"text":canvas.accessibilityLabel ?? "","rect":["x":r.minX,"y":r.minY,"width":r.width,"height":r.height]])
                    }
                    view.subviews.forEach(record)
                }
                record(host.view)
                if onlyHero {
                    print("CAPTURE_VIEW_BOUNDS",host.view.bounds,host.view.frame,container.view.bounds)
                    func frames(_ view:UIView) {
                        if let canvas=view as? WebTextCanvas { print("HERO_CANVAS_RECT",canvas.accessibilityLabel ?? "",canvas.convert(canvas.bounds,to:host.view)) }
                        view.subviews.forEach(frames)
                    }
                    frames(host.view)
                }
                window.isHidden=true
            }
        }
        let rects=XCTAttachment(data:try JSONSerialization.data(withJSONObject:textRects,options:[.prettyPrinted,.sortedKeys]),uniformTypeIdentifier:"public.json")
        rects.name="ios-\(phase)-text-rects";rects.lifetime = .keepAlways;add(rects)
    }

    func testCaptureMobileWebKit() async throws {
        let scene=try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap{$0 as? UIWindowScene}.first)
        let previous=scene.windows.first{$0.isKeyWindow}; defer { previous?.makeKey() }
        let config=WKWebViewConfiguration(); config.websiteDataStore = .nonPersistent()
        config.defaultWebpagePreferences.preferredContentMode = .mobile
        // Source reduced-motion mode produces stable layout comparisons; normal motion is captured separately.
        let web=WKWebView(frame:.zero,configuration:config)
        web.scrollView.contentInsetAdjustmentBehavior = .never
        let host=UIViewController();host.view=web
        let window=UIWindow(windowScene:scene);window.rootViewController=host
        window.frame=CGRect(origin:.zero,size:sizes[0]);window.makeKeyAndVisible();web.frame=window.bounds
        web.load(URLRequest(url:URL(string:"https://eunora-frontend.edococo4.workers.dev/")!))
        for _ in 0..<100 {
            if let ready=try? await web.evaluateJavaScript("document.readyState === 'complete' && !!document.querySelector('#hero h1')"),ready as? Bool == true { break }
            try await Task.sleep(for:.milliseconds(200))
        }
        let heroReady=try await web.evaluateJavaScript("!!document.querySelector('#hero h1')") as? Bool
        XCTAssertEqual(heroReady,true)
        try await Task.sleep(for:.seconds(4))
        var audit:[[String:Any]]=[]
        for size in sizes {
            window.frame=CGRect(origin:.zero,size:size);web.frame=window.bounds;web.setNeedsLayout();web.layoutIfNeeded()
            _=try await web.evaluateJavaScript("window.scrollTo({top:0,behavior:'instant'})")
            try await Task.sleep(for:.milliseconds(2100))
            let data=try await web.evaluateJavaScript("""
            (()=>({ capturedAt:new Date().toISOString(), viewport:{width:innerWidth,height:innerHeight,clientWidth:document.documentElement.clientWidth,dpr:devicePixelRatio},
            scripts:[...document.scripts].map(s=>s.src).filter(Boolean),
            elements:[...document.querySelectorAll('section,h1,h2,.topbar')].map(e=>{const r=e.getBoundingClientRect(),s=getComputedStyle(e);return {tag:e.tagName,id:e.id,text:e.tagName[0]==='H'?e.textContent:null,rect:{x:r.x,y:r.y,width:r.width,height:r.height},font:s.font,lineHeight:s.lineHeight,letterSpacing:s.letterSpacing,color:s.color,background:s.background,padding:s.padding,borderRadius:s.borderRadius,boxShadow:s.boxShadow}}),
            colors:Object.fromEntries(['steel','sky','sand','foam','navy','muted','gold'].map(k=>[k,getComputedStyle(document.documentElement).getPropertyValue('--'+k)]))}))()
            """) as? [String:Any] ?? [:]
            audit.append(data)
            for id in ["hero","destination","quests","storm","letters","chat","sailor","notebook","feedback","lighthouse","shore"] {
                _=try await web.evaluateJavaScript("""
                (()=>{const e=document.getElementById('\(id)');let y=0,n=e;while(n){y+=n.offsetTop;n=n.offsetParent;} window.scrollTo({top:y,behavior:'instant'});return y;})()
                """)
                try await Task.sleep(for:.milliseconds(2100))
                let shot=try await web.takeSnapshot(configuration:nil)
                keep(shot,"web__\(id)__\(Int(size.width))x\(Int(size.height))")
            }
            func click(_ label:String) async throws {
                let literal=String(data:try JSONSerialization.data(withJSONObject:label,options:.fragmentsAllowed),encoding:.utf8)!
                let clicked=try await web.evaluateJavaScript("(()=>{const scope=document.querySelector('[role=dialog]')||document;const e=[...scope.querySelectorAll('button')].find(e=>e.textContent.trim()===\(literal)||e.textContent.trim().endsWith(\(literal))||e.getAttribute('aria-label')===\(literal));e?.click();return !!e})()") as? Bool
                XCTAssertEqual(clicked,true,"Missing public control: \(label)")
                try await Task.sleep(for:.milliseconds(450))
            }
            func shot(_ name:String) async throws { keep(try await web.takeSnapshot(configuration:nil),"web__\(name)__\(Int(size.width))x\(Int(size.height))") }
            try await click("Log in");try await shot("login")
            try await click("Sign up");try await shot("signup")
            // Do not enter an age, agree to terms, or submit any form.
            try await click("Log in");try await click("Forgot your password?");try await shot("recovery");try await click("Close")
            for kind in ["about","privacy","terms","rules"] {
                _=try await web.evaluateJavaScript("window.dispatchEvent(new CustomEvent('eunora-info',{detail:'\(kind)'}))")
                try await Task.sleep(for:.milliseconds(450));try await shot(kind);try await click("Close")
            }
            _=try await web.evaluateJavaScript("document.getElementById('lighthouse').scrollIntoView({behavior:'instant'})")
            try await Task.sleep(for:.milliseconds(2100))
            for (label,name) in [("Learn","learn"),("Self-Check","quiz"),("Resources","resources"),("For family & friends","family")] {
                try await click(label);try await shot("lighthouse-"+name)
            }
        }
        let attachment=XCTAttachment(data:try JSONSerialization.data(withJSONObject:audit,options:[.prettyPrinted,.sortedKeys]),uniformTypeIdentifier:"public.json")
        attachment.name="web-mobile-computed-styles";attachment.lifetime = .keepAlways;add(attachment)
        window.isHidden=true
    }
    private func keep(_ image:UIImage,_ name:String) {
        let attachment=XCTAttachment(image:image);attachment.name=name;attachment.lifetime = .keepAlways;add(attachment)
    }
}
#endif
