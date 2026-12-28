//
//  EunoraUITestsLaunchTests.swift
//  EunoraUITests
//
//  Created by Kirin Inoue on 2026/09/05.
//

import XCTest

final class EunoraUITestsLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        false
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() async throws {
        let app = XCUIApplication()
        app.launchArguments=["--ui-testing"]
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout:12))

        // Header accessibility can appear during the source Hero grow animation.
        try await Task.sleep(for:.milliseconds(1900))

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
