#if PARITY_CAPTURE && canImport(UIKit)
import XCTest
import UIKit
import WebKit
@testable import Eunora

@MainActor final class WebAuxiliaryCaptureTests:XCTestCase {
    func testPublicAuxiliaryStatesAndComputedStyles() async throws {
        let sizes:[CGSize]=[.init(width:375,height:667),.init(width:375,height:812),.init(width:390,height:844),.init(width:393,height:852),.init(width:402,height:874),.init(width:430,height:932),.init(width:440,height:956)]
        let scene=try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap{$0 as? UIWindowScene}.first)
        let previous=scene.windows.first{$0.isKeyWindow};defer{previous?.makeKey()}
        let config=WKWebViewConfiguration();config.websiteDataStore = .nonPersistent();config.defaultWebpagePreferences.preferredContentMode = .mobile
        let web=WKWebView(frame:.zero,configuration:config);web.scrollView.contentInsetAdjustmentBehavior = .never
        let controller=UIViewController();controller.view.addSubview(web)
        let window=UIWindow(windowScene:scene);window.rootViewController=controller;window.makeKeyAndVisible()
        var audit:[[String:Any]]=[]
        func js(_ code:String) async throws {_=try await web.evaluateJavaScript(code)}
        func click(_ label:String) async throws {
            let literal=String(data:try JSONSerialization.data(withJSONObject:label,options:.fragmentsAllowed),encoding:.utf8)!
            let result=try await web.evaluateJavaScript("(()=>{const s=document.querySelector('[role=dialog]')||document;const e=[...s.querySelectorAll('button')].find(e=>e.textContent.trim()===\(literal)||e.textContent.trim().endsWith(\(literal))||e.getAttribute('aria-label')===\(literal));e?.click();return !!e})()") as? Bool
            XCTAssertEqual(result,true,label);try await Task.sleep(for:.milliseconds(450))
        }
        func scroll(_ id:String) async throws {
            // Same naturalTop algorithm used by the public site's navigation.
            try await js("(()=>{const e=document.getElementById('\(id)');const {position,transform,top}=e.style;e.style.position='relative';e.style.transform='none';e.style.top='auto';const y=e.getBoundingClientRect().top+scrollY;e.style.position=position;e.style.transform=transform;e.style.top=top;window.scrollTo({top:Math.max(0,y),behavior:'instant'})})()")
            try await Task.sleep(for:.milliseconds(2100))
        }
        func shot(_ name:String,_ size:CGSize) async throws {
            let data=try await web.evaluateJavaScript("""
            (()=>({capturedAt:new Date().toISOString(),viewport:{width:innerWidth,height:innerHeight},scrollY,
            elements:[...document.querySelectorAll('section,h1,h2,p,button,input,select,label,[role=dialog],.scroll-modal,.scroll-body,.bottle-card,.rs-card')].map(e=>{
            const r=e.getBoundingClientRect(),s=getComputedStyle(e);return {tag:e.tagName,id:e.id,classes:e.className,text:e.textContent?.trim().slice(0,160),rect:{x:r.x,y:r.y,width:r.width,height:r.height},font:s.font,lineHeight:s.lineHeight,letterSpacing:s.letterSpacing,color:s.color,background:s.background,padding:s.padding,margin:s.margin,gap:s.gap,border:s.border,borderRadius:s.borderRadius,boxShadow:s.boxShadow,transform:s.transform,opacity:s.opacity,filter:s.filter,backdropFilter:s.backdropFilter,animation:s.animation,transition:s.transition}})}))()
            """) as? [String:Any] ?? [:]
            var row=data;row["state"]=name;audit.append(row)
            let a=XCTAttachment(image:try await web.takeSnapshot(configuration:nil));a.name="web__\(name)__\(Int(size.width))x\(Int(size.height))";a.lifetime = .keepAlways;add(a)
        }
        for size in sizes {
            web.frame=CGRect(origin:.zero,size:size)
            web.load(URLRequest(url:URL(string:"https://eunora-frontend.edococo4.workers.dev/")!))
            var ready=false
            for _ in 0..<150 {
                ready=(try? await web.evaluateJavaScript("document.readyState==='complete' && !!document.getElementById('hero')")) as? Bool == true
                if ready {break};try await Task.sleep(for:.milliseconds(100))
            }
            XCTAssertTrue(ready);try await Task.sleep(for:.seconds(4))
            try await js("document.querySelector('button[aria-label=\"Open menu\"]')?.click()")
            try await Task.sleep(for:.milliseconds(450));try await shot("menu",size)
            try await js("document.querySelector('button[aria-label=\"Close menu\"]')?.click()")
            try await Task.sleep(for:.milliseconds(450))
            try await scroll("destination");try await click("Log in or sign up");try await shot("login-reason",size);try await click("Close")
            try await scroll("letters")
            try await js("[...document.querySelectorAll('button')].find(e=>e.textContent.startsWith('Read all'))?.click()")
            try await Task.sleep(for:.milliseconds(450));try await shot("shelf",size)
            try await js("[...document.querySelector('[role=dialog]').querySelectorAll('button')].find(e=>e.textContent.includes('Maya'))?.click()")
            try await Task.sleep(for:.seconds(3));try await shot("letter-open",size)
            try await js("document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}))")
            try await scroll("chat")
            let opened=try await web.evaluateJavaScript("(()=>{const e=document.querySelector('.rs-card[aria-current=true]');e?.click();return !!e})()") as? Bool
            XCTAssertEqual(opened,true);try await Task.sleep(for:.seconds(1));try await shot("crew-preview",size)
            try await scroll("lighthouse")
            for (label,name) in [("Learn","learn"),("Self-Check","quiz"),("Resources","resources"),("For family & friends","family")] {
                try await click(label);try await shot("lighthouse-"+name,size)
            }
        }
        let a=XCTAttachment(data:try JSONSerialization.data(withJSONObject:audit,options:[.prettyPrinted,.sortedKeys]),uniformTypeIdentifier:"public.json")
        a.name="web-public-state-computed-styles";a.lifetime = .keepAlways;add(a);window.isHidden=true
    }
}
#endif
