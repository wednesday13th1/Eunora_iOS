import Testing
import Foundation
import CoreGraphics
@testable import Eunora

@MainActor struct EunoraTests {
    @Test func dailyRotationMatchesJavaScriptAcrossRoundBoundaries() throws {
        struct Fixture:Decodable { struct Category:Decodable { let id:String; let quests:[String] }; let day:String; let categories:[Category] }
        let bundle=Bundle(for:BundleMarker.self)
        let url=try #require(bundle.url(forResource:"web-rotation",withExtension:"json"))
        let fixtures=try JSONDecoder().decode([Fixture].self,from:Data(contentsOf:url))
        for fixture in fixtures {
            for expected in fixture.categories {
                let category=try #require(WebCatalog.shared.categories.first { $0.id == expected.id })
                #expect(DailyRotation.pick(category.quests,category:category.id,day:fixture.day).map(\.id) == expected.quests)
            }
        }
    }
    @Test func invalidSavedLookKeepsCompatibleDefaultsAndExistingValidIDs() {
        let draft=SailLook(avatar:["hat":"obsolete","jacket":"pink","accessory":"none"],placed:["shelf","obsolete","teaset"])
        let result=draft.validated(using:WebCatalog.shared)
        #expect(result.avatar["hat"] == "sailor")
        #expect(result.avatar["jacket"] == "pink")
        #expect(result.placed == ["shelf","teaset"])
    }
    @Test func visitorDraftDoesNotResetWhenSectionReappears() {
        let draft=SailorDraft()
        draft.updateAccount(nil)
        draft.look.avatar["hat"]="beanie"
        draft.category="jackets"
        draft.updateAccount(nil)
        #expect(draft.look.avatar["hat"] == "beanie")
        #expect(draft.category == "jackets")
    }
    @Test func legacyProfileWithoutOptionalColumnsStillDecodes() throws {
        let data=Data(#"{"id":"sample","sailor_name":"Sailor","total_xp":123,"completed_quests":["a1"],"quests_day":"2026-12-27"}"#.utf8)
        let profile=try JSONDecoder().decode(SailorProfile.self,from:data)
        #expect(profile.total_xp == 123)
        #expect(profile.sailor_look == nil)
        #expect(profile.completed_quests == ["a1"])
    }
    @Test func everyBundledLayerAndArtworkExists() throws {
        let names=["avatar-head","avatar-hat-sailor","avatar-hat-beanie","avatar-jacket-stripes","avatar-jacket-pink","avatar-aura-sparkle","cabin-base","cabin-floor","cabin-porthole","bottle-cork"]
        for name in names { #expect(Bundle.main.url(forResource:name,withExtension:"png") != nil) }
        for item in WebCatalog.shared.decor { #expect(Bundle.main.url(forResource:"cabin-"+item.id,withExtension:"png") != nil) }
        let letters:[WebLetter]=BundleData.load("letters")
        #expect(letters.count == 6)
        #expect(Set(letters.map(\.id)).count == letters.count)
    }
    @Test func imageCacheCoalescesIdenticalDecodedImages() async throws {
        async let a=ArtworkCache.shared.image(name:"avatar-head",pixels:320)
        async let b=ArtworkCache.shared.image(name:"avatar-head",pixels:320)
        let (first,second)=await(a,b)
        let image=try #require(first)
        #expect(image === second)
        #expect(max(image.width,image.height) <= 320)
    }
}
private final class BundleMarker:NSObject {}

#if canImport(UIKit)
import SwiftUI
import UIKit
import XCTest

@MainActor final class ResponsiveSnapshotTests:XCTestCase {
    func testSevenRequestedLogicalSizes() async throws {
        let sizes:[CGSize] = [CGSize(width:375,height:667),CGSize(width:375,height:812),CGSize(width:390,height:844),CGSize(width:393,height:852),CGSize(width:402,height:874),CGSize(width:430,height:932),CGSize(width:440,height:956)]
        let scene=try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let previous=scene.windows.first { $0.isKeyWindow }
        defer { previous?.makeKey() }
        for size in sizes {
            let host=UIHostingController(rootView:HeroView(height:size.height,onEnter:{}).frame(width:size.width,height:size.height).coordinateSpace(name:"voyage").environment(\.eunoraMotionActive,false).ignoresSafeArea())
            host.safeAreaRegions=[]
            let window=UIWindow(windowScene:scene)
            let container=UIViewController();window.rootViewController=container
            window.frame=CGRect(origin:.zero,size:size);window.makeKeyAndVisible()
            container.addChild(host);container.view.addSubview(host.view);host.didMove(toParent:container)
            host.view.translatesAutoresizingMaskIntoConstraints=false
            NSLayoutConstraint.activate([host.view.leadingAnchor.constraint(equalTo:container.view.leadingAnchor),host.view.topAnchor.constraint(equalTo:container.view.topAnchor),host.view.widthAnchor.constraint(equalToConstant:size.width),host.view.heightAnchor.constraint(equalToConstant:size.height)])
            container.view.setNeedsLayout();container.view.layoutIfNeeded();host.view.setNeedsLayout();host.view.layoutIfNeeded()
            try await Task.sleep(for:.milliseconds(200))
            let renderer=UIGraphicsImageRenderer(size:size)
            var rendered=false
            let image=renderer.image { _ in rendered=host.view.drawHierarchy(in:CGRect(origin:.zero,size:size),afterScreenUpdates:true) }
            XCTAssertTrue(rendered,"UIKit must actually draw the SwiftUI hierarchy")
            XCTAssertEqual(image.size,size)
            let cg=try XCTUnwrap(image.cgImage)
            let bytes=try XCTUnwrap(cg.dataProvider?.data)
            let pointer=try XCTUnwrap(CFDataGetBytePtr(bytes))
            let offset=min(CFDataGetLength(bytes)-4,cg.bytesPerRow*(cg.height/2)+(cg.width/2)*4)
            XCTAssertGreaterThan(Int(pointer[offset])+Int(pointer[offset+1])+Int(pointer[offset+2]),30,"A black or transparent capture is not a layout result")
            if size.width == 375 && size.height == 667 {
                func frames(_ view:UIView) {
                    if let canvas=view as? WebTextCanvas { print("WEB_TEXT_RECT",canvas.accessibilityLabel ?? "",canvas.convert(canvas.bounds,to:host.view)) }
                    view.subviews.forEach(frames)
                }
                frames(host.view)
            }
            let attachment=XCTAttachment(image:image)
            attachment.name="home-\(Int(size.width))x\(Int(size.height))"
            attachment.lifetime = .keepAlways
            add(attachment)
            window.isHidden=true
        }
    }
}
#endif
