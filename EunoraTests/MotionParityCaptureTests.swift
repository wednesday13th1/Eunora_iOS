#if PARITY_CAPTURE && canImport(UIKit)
import XCTest
import SwiftUI
import UIKit
import WebKit
@testable import Eunora

@MainActor final class MotionParityCaptureTests:XCTestCase {
    func testRecordWebPublicMotion() async throws {
        let scene=try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap{$0 as? UIWindowScene}.first)
        let previous=scene.windows.first{$0.isKeyWindow};defer{previous?.makeKey()}
        let config=WKWebViewConfiguration();config.websiteDataStore = .nonPersistent();config.defaultWebpagePreferences.preferredContentMode = .mobile
        let web=WKWebView(frame:.zero,configuration:config);web.scrollView.contentInsetAdjustmentBehavior = .never
        let controller=UIViewController();controller.view=web
        let window=UIWindow(windowScene:scene);window.rootViewController=controller;window.makeKeyAndVisible();web.frame=window.bounds
        var events:[[String:Any]]=[]
        func event(_ name:String) async throws {let value=try await web.evaluateJavaScript("performance.now()");events.append(["event":name,"webMilliseconds":value ?? NSNull()])}
        func js(_ code:String) async throws {_=try await web.evaluateJavaScript(code)}
        web.load(URLRequest(url:URL(string:"https://eunora-frontend.edococo4.workers.dev/")!))
        for _ in 0..<100 {
            if (try? await web.evaluateJavaScript("!!document.querySelector('#hero h1')")) as? Bool == true {break}
            try await Task.sleep(for:.milliseconds(100))
        }
        try await event("hero-dom-ready");try await Task.sleep(for:.seconds(5))
        try await js("document.getElementById('letters').scrollIntoView({behavior:'instant'})")
        try await Task.sleep(for:.seconds(2))
        try await js("window.scrollBy({top:innerHeight*0.6,behavior:'instant'})")
        try await Task.sleep(for:.seconds(1));try await event("floating-bottle-click")
        try await js("document.querySelector('.bottle-card')?.click()")
        try await Task.sleep(for:.seconds(5))
        try await js("document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}))")
        try await js("[...document.querySelectorAll('button')].find(e=>e.textContent.startsWith('Read all'))?.click()")
        try await Task.sleep(for:.seconds(1))
        try await event("shelf-maya-click")
        try await js("[...document.querySelector('[role=dialog]').querySelectorAll('button')].find(e=>e.textContent.includes('Maya'))?.click()")
        try await Task.sleep(for:.seconds(4))
        try await js("document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}))")
        try await js("document.getElementById('quests').scrollIntoView({behavior:'instant'});document.querySelector('.gm-svg').scrollIntoView({block:'center',behavior:'instant'})")
        try await Task.sleep(for:.seconds(2))
        try await event("gumball-handle-click")
        try await js("document.querySelector('.gm-svg [role=button]')?.dispatchEvent(new MouseEvent('click',{bubbles:true}))")
        try await Task.sleep(for:.milliseconds(2300))
        try await event("gumball-open-click")
        try await js("document.querySelector('.gm-drop')?.dispatchEvent(new MouseEvent('click',{bubbles:true}))")
        try await Task.sleep(for:.seconds(2))
        let data=try JSONSerialization.data(withJSONObject:events,options:[.prettyPrinted,.sortedKeys])
        let a=XCTAttachment(data:data,uniformTypeIdentifier:"public.json");a.name="web-motion-events";a.lifetime = .keepAlways;add(a)
        window.isHidden=true
    }
}
#endif
