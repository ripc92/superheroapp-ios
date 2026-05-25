//
//  Superhero_AppUITestsLaunchTests.swift
//  Superhero AppUITests
//
//  Created by Richard Isaac Pérez Caycho on 22/05/2026.

import XCTest

final class Superhero_AppUITestsLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        true
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() throws {
        let app = XCUIApplication()
        app.launchEnvironment["SUPERHERO_UI_TESTING"] = "1"
        app.launchEnvironment["SUPERHERO_UI_TEST_SCENARIO"] = "populated"   
        app.launch()

        XCTAssertTrue(app.staticTexts["Batman"].waitForExistence(timeout: 4))

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
