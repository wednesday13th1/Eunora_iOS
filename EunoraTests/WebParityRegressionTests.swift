#if canImport(UIKit)
import XCTest
import UIKit
@testable import Eunora

@MainActor final class WebParityRegressionTests:XCTestCase {
    func testHeroLineBoxesMatchMobileWebKit() throws {
        EunoraTheme.registerFonts()
        let roman=try XCTUnwrap(UIFont(name:"PlayfairDisplay-Regular",size:40))
        let italic=try XCTUnwrap(UIFont(name:"PlayfairDisplay-Italic",size:40))
        let title=NSMutableAttributedString(string:"Chart your course to ",attributes:[.font:roman])
        title.append(NSAttributedString(string:"brighter waters.",attributes:[.font:italic]))
        let view=WebTextCanvas();view.configure(text:title,lineHeight:46,centered:true,heading:true)
        // Independent reference: iOS WebKit reports H1 offsetHeight 92 at a 327px content width.
        XCTAssertEqual(view.textHeight(width:327),92,accuracy:0.01)
        let body=NSAttributedString(string:"A safe haven for teens navigating anorexia and recovery. Choose your favorite destination, read warm letters from survivors, join your crew, find your lighthouse, and sail towards what makes you feel whole.",attributes:[.font:try XCTUnwrap(UIFont(name:"Quicksand-Regular",size:18))])
        view.configure(text:body,lineHeight:31.5,centered:true,heading:false)
        XCTAssertEqual(view.textHeight(width:327),189,accuracy:0.01)
    }
    func testAgeBoundaryWaitsUntilEndOfBirthMonth() throws {
        var calendar=Calendar(identifier:.gregorian);calendar.timeZone = .current
        let before=try XCTUnwrap(calendar.date(from:DateComponents(year:2026,month:12,day:28)))
        let after=try XCTUnwrap(calendar.date(from:DateComponents(year:2027,month:1,day:1)))
        XCTAssertTrue(AuthenticationView.isUnder13(year:2013,month:12,now:before))
        XCTAssertFalse(AuthenticationView.isUnder13(year:2013,month:12,now:after))
        XCTAssertFalse(AuthenticationView.isUnder13(year:2013,month:11,now:before))
    }
    func testCorkAndUnfurlMatchSourceKeyframeBoundaries() {
        // Recorded CSS keyframe positions, independent of the interpolation implementation.
        let cork=WebMotionSampling.cork(at:0.2925)
        XCTAssertEqual(cork.y,-62,accuracy:0.02);XCTAssertEqual(cork.x,0.4,accuracy:0.02);XCTAssertEqual(cork.angle,-24,accuracy:0.02)
        let middle=WebMotionSampling.letter(at:0.58)
        XCTAssertEqual(middle.angle,14,accuracy:0.03);XCTAssertEqual(middle.scale,0.74,accuracy:0.002)
        XCTAssertEqual(WebMotionSampling.letter(at:0).opacity,0)
        XCTAssertEqual(WebMotionSampling.letter(at:0.94).angle,0,accuracy:0.02)
    }
    func testProductionBuildIdentifiesNativeRoot() {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey:"EunoraUIRoot") as? String,"NativeWebVoyage")
    }
}
#endif
