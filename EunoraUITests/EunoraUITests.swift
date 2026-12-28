import XCTest

final class EunoraUITests:XCTestCase {
    override func setUpWithError() throws { continueAfterFailure=false }
    @MainActor private func launch()->XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app=XCUIApplication()
        app.launchArguments=["--ui-testing"]
        app.launch()
        XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout:10))
        let ready=NSPredicate(format:"hittable == true")
        XCTAssertEqual(XCTWaiter.wait(for:[XCTNSPredicateExpectation(predicate:ready,object:app.buttons["Open menu"])],timeout:5),.completed)
        return app
    }
    @MainActor private func go(_ title:String,group:String,app:XCUIApplication) {
        app.buttons["Open menu"].tap()
        app.buttons[group].tap()
        app.buttons[title].tap()
    }
    @MainActor func testBottleUnfurlsAndCloses() async throws {
        let app=launch()
        go("Letters in bottles",group:"Community",app:app)
        let all=app.buttons["all-letters"]
        XCTAssertTrue(all.waitForExistence(timeout:5)); all.tap()
        let search=app.textFields["letter-search"]
        XCTAssertTrue(search.waitForExistence(timeout:3)); search.tap(); search.typeText("Maya")
        app.buttons["Open letter from Maya, 19"].tap()
        let close=app.buttons["Close letter"]
        XCTAssertTrue(close.waitForExistence(timeout:5))
        XCTAssertTrue(app.staticTexts["A letter from Maya, 19"].exists)
        // The source reveals the text at 980ms, then animates it for 800ms.
        try await Task.sleep(for:.milliseconds(1900))
        let attachment=XCTAttachment(screenshot:app.screenshot()); attachment.name="letters-open"; attachment.lifetime = .keepAlways; add(attachment)
        close.tap()
        XCTAssertTrue(all.waitForExistence(timeout:3))
    }
    @MainActor func testSailorDraftSurvivesSectionNavigation() {
        let app=launch()
        go("Sailor & cabin",group:"My ship",app:app)
        let beanie=app.buttons["Cozy Beanie"]
        for index in 0..<8 where !beanie.isHittable {
            app.swipeUp(velocity:.slow)
            let shot=XCTAttachment(screenshot:app.screenshot()); shot.name="sailor-scroll-\(index)"; shot.lifetime = .keepAlways; add(shot)
        }
        XCTAssertTrue(beanie.waitForExistence(timeout:5)); beanie.tap()
        XCTAssertEqual(beanie.value as? String,"Equipped")
        go("Letters in bottles",group:"Community",app:app)
        go("Sailor & cabin",group:"My ship",app:app)
        for index in 0..<8 where !beanie.isHittable {
            app.swipeUp(velocity:.slow)
            let shot=XCTAttachment(screenshot:app.screenshot()); shot.name="sailor-scroll-\(index)"; shot.lifetime = .keepAlways; add(shot)
        }
        XCTAssertEqual(beanie.value as? String,"Equipped")
        let attachment=XCTAttachment(screenshot:app.screenshot()); attachment.name="sailor-beanie"; attachment.lifetime = .keepAlways; add(attachment)
    }
    @MainActor func testLoginValidationAndClosePreservePage() {
        let app=launch()
        app.buttons["Log in"].firstMatch.tap()
        XCTAssertTrue(app.textFields["Sailor name"].waitForExistence(timeout:3))
        XCTAssertFalse(app.buttons.matching(identifier:"Log in").allElementsBoundByIndex.last!.isEnabled)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.buttons["Open menu"].exists)
    }
    @MainActor func testLetterSearchAndInformationSheet() {
        let app=launch()
        go("Letters in bottles",group:"Community",app:app)
        app.buttons["all-letters"].tap()
        let search=app.textFields["letter-search"]
        XCTAssertTrue(search.waitForExistence(timeout:3)); search.tap(); search.typeText("No matching sailor 73921")
        XCTAssertTrue(app.staticTexts["No letters match."].waitForExistence(timeout:3))
        app.buttons["Close letters"].tap()
        go("Stay connected",group:"Learn & help",app:app)
        let privacy=app.buttons["Privacy"]
        for _ in 0..<3 where !privacy.isHittable { app.swipeUp() }
        privacy.tap()
        XCTAssertTrue(app.buttons["Close information"].waitForExistence(timeout:3))
        app.buttons["Close information"].tap()
    }
    @MainActor func testLaunchPerformance() {
        let app=XCUIApplication(); app.launchArguments=["--ui-testing"]
        measure(metrics:[XCTApplicationLaunchMetric()]) { app.launch() }
    }
}
