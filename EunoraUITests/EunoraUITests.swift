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
        if app.buttons[group].value as? String != "Expanded" { app.buttons[group].tap() }
        app.buttons[title].tap()
    }
    @MainActor func testNormalLaunchUsesNativeWebRoot() async throws {
        XCUIDevice.shared.orientation = .portrait
        let app=XCUIApplication(); app.launchArguments=[]; app.launch()
        XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout:15))
        try await Task.sleep(for:.seconds(2))
        XCTAssertFalse(app.buttons["Map"].exists,"Normal launch must use the same native Web root, not RootTabView")
        XCTAssertTrue(app.buttons["begin-journey"].exists)
        let shot=XCTAttachment(screenshot:app.screenshot());shot.name="normal-launch-root";shot.lifetime = .keepAlways;add(shot)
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
        app.buttons["header-login"].tap()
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
    @MainActor func testCrewSliderArrowAndPositionSurviveNavigation() async throws {
        let app=launch();go("Crew chat",group:"Community",app:app)
        let next=app.buttons["Next letters"]
        XCTAssertTrue(next.waitForExistence(timeout:5));XCTAssertTrue(next.isHittable)
        next.tap();try await Task.sleep(for:.seconds(1))
        let page=app.staticTexts["crew-page"];let selected=page.label
        XCTAssertTrue(selected.hasPrefix("2"))
        go("Letters in bottles",group:"Community",app:app);go("Crew chat",group:"Community",app:app)
        XCTAssertEqual(page.label,selected)
    }
    @MainActor func testDestinationNavigationRespectsHeader() async throws {
        let app=launch();go("Choose destination",group:"Voyage",app:app)
        try await Task.sleep(for:.seconds(2))
        let heading=app.staticTexts["WHERE ARE YOU SAILING?"]
        XCTAssertTrue(heading.waitForExistence(timeout:3))
        XCTAssertGreaterThanOrEqual(heading.frame.minY,app.buttons["Open menu"].frame.maxY,"Section heading must remain below the native safe-area header")
        let a=XCTAttachment(screenshot:app.screenshot());a.name="destination-with-navigation";a.lifetime = .keepAlways;add(a)
    }
    @MainActor func testPublicSignupAndRecoveryFormsWithoutSubmitting() {
        let app=launch();app.buttons["header-login"].tap()
        app.buttons["auth-signup-tab"].tap()
        XCTAssertTrue(app.secureTextFields["Retype password"].waitForExistence(timeout:3))
        XCTAssertTrue(app.buttons["birth-month"].exists || app.popUpButtons["birth-month"].exists)
        app.buttons["Close"].tap();app.buttons["header-login"].tap()
        let recovery=app.buttons["Forgot your password?"]
        for _ in 0..<3 where !recovery.isHittable { app.swipeUp(velocity:.slow) }
        recovery.tap()
        XCTAssertTrue(app.textFields["Recovery code"].waitForExistence(timeout:3))
        XCTAssertTrue(app.secureTextFields["New password"].exists)
        app.buttons["Back to log in"].tap()
        XCTAssertTrue(app.buttons["auth-signup-tab"].exists)
        app.buttons["Close"].tap()
    }
#if PARITY_CAPTURE
    @MainActor func testFirstInteractiveObservation() async throws {
        let app=XCUIApplication();app.launchArguments=["--ui-testing"]
        var observations:[Double]=[]
        for _ in 0..<3 {
            app.terminate();let start=Date.now;app.launch()
            let menu=app.buttons["Open menu"]
            XCTAssertTrue(menu.waitForExistence(timeout:15))
            let expected=XCTNSPredicateExpectation(predicate:NSPredicate(format:"hittable == true"),object:menu)
            XCTAssertEqual(XCTWaiter.wait(for:[expected],timeout:10),.completed)
            observations.append(Date.now.timeIntervalSince(start))
        }
        let a=XCTAttachment(data:try JSONSerialization.data(withJSONObject:["unit":"seconds","method":"XCTest launch call to menu AX hittable, includes automation overhead","values":observations],options:[.prettyPrinted,.sortedKeys]),uniformTypeIdentifier:"public.json")
        a.name="first-interactive-observation";a.lifetime = .keepAlways;add(a)
    }
    @MainActor func testRecordNativePublicMotion() async throws {
        let app=XCUIApplication();app.launchArguments=[];app.launch()
        XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout:15))
        try await Task.sleep(for:.seconds(4))
        go("Letters in bottles",group:"Community",app:app)
        let all=app.buttons["all-letters"];XCTAssertTrue(all.waitForExistence(timeout:5))
        // Match the Web recording's gallery progress, including the native safe top.
        app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.82)).press(forDuration:0.1,thenDragTo:app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.15)),withVelocity:.slow,thenHoldForDuration:0.1)
        let bottles=app.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Read letter from"))
        for _ in 0..<5 {
            if let bottle=bottles.allElementsBoundByIndex.first(where:{$0.isHittable}) { bottle.tap();break }
            app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.8)).press(forDuration:0.1,thenDragTo:app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.55)),withVelocity:.slow,thenHoldForDuration:0.1)
        }
        XCTAssertTrue(app.buttons["Close letter"].waitForExistence(timeout:5))
        try await Task.sleep(for:.seconds(3));app.buttons["Close letter"].tap()
        all.tap()
        let search=app.textFields["letter-search"];XCTAssertTrue(search.waitForExistence(timeout:3));search.tap();search.typeText("Maya")
        app.buttons["Open letter from Maya, 19"].tap()
        XCTAssertTrue(app.buttons["Close letter"].waitForExistence(timeout:5))
        try await Task.sleep(for:.seconds(3));app.buttons["Close letter"].tap()
        go("Quests",group:"Voyage",app:app)
        let handles=app.buttons.matching(identifier:"Turn the handle")
        for _ in 0..<40 {
            if let handle=handles.allElementsBoundByIndex.first(where:{$0.isHittable}) {
                // Keep the machine and its result visible, rather than stopping
                // at the first hittable sliver at the bottom of the viewport.
                for _ in 0..<3 {
                    let target=app.frame.height*(handle.frame.height>100 ? 0.35 : 0.52)
                    let delta=handle.frame.midY-target
                    if abs(delta)<16 { break }
                    let start:CGFloat=delta>0 ? 0.82 : 0.2
                    let end=min(0.85,max(0.15,start-delta/app.frame.height))
                    app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:start)).press(forDuration:0.1,thenDragTo:app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:end)),withVelocity:.slow,thenHoldForDuration:0.1)
                }
                handle.tap();break
            }
            app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.8)).press(forDuration:0.1,thenDragTo:app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.55)),withVelocity:.slow,thenHoldForDuration:0.1)
        }
        try await Task.sleep(for:.milliseconds(2300))
        let ball=app.buttons["Tap your gumball to open it!"]
        XCTAssertTrue(ball.waitForExistence(timeout:3));ball.tap()
        try await Task.sleep(for:.seconds(2))
    }
    @MainActor func testPhase2PublicInteractionMetrics() async throws {
        try await measurePublicJourney(bundle:"pudding.inoue.Eunora")
    }
    @MainActor func testPhase2BaselineInteractionMetrics() async throws {
        try await measurePublicJourney(bundle:"app.eunora.Phase2Baseline")
    }
    @MainActor private func measurePublicJourney(bundle:String) async throws {
        XCUIDevice.shared.orientation = .portrait
        let app=XCUIApplication(bundleIdentifier:bundle)
        app.launchArguments=["--ui-testing","--export-parity-metrics"];app.launch()
        XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout:15))
        try await Task.sleep(for:.seconds(3))
        let options=XCTMeasureOptions();options.iterationCount=3
        measure(metrics:[XCTClockMetric(),XCTCPUMetric(application:app),XCTMemoryMetric(application:app),XCTHitchMetric(application:app)],options:options) {
            go("Letters in bottles",group:"Community",app:app)
            let all=app.buttons["all-letters"];XCTAssertTrue(all.waitForExistence(timeout:5));all.tap()
            let search=app.textFields["letter-search"];XCTAssertTrue(search.waitForExistence(timeout:3));search.tap();search.typeText("Maya")
            app.buttons["Open letter from Maya, 19"].tap()
            XCTAssertTrue(app.buttons["Close letter"].waitForExistence(timeout:5))
            // Compare the complete 980ms + 100ms + 800ms reveal in both versions.
            Thread.sleep(forTimeInterval:2)
            app.buttons["Close letter"].tap();app.buttons["Eunora Home"].tap()
        }
        XCUIDevice.shared.press(.home)
        try await Task.sleep(for:.seconds(1))
    }
#endif
    @MainActor func testLaunchPerformance() {
        let app=XCUIApplication(); app.launchArguments=["--ui-testing"]
        measure(metrics:[XCTApplicationLaunchMetric()]) { app.launch() }
    }
}
