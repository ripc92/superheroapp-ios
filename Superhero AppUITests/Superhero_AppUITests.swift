//
//  Superhero_AppUITests.swift
//  Superhero AppUITests
//
//  Created by Richard Isaac Pérez Caycho on 22/05/2026.

import XCTest

final class Superhero_AppUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSuperheroListShowsItems() throws {
        let app = launchApp(scenario: "populated")

        XCTAssertTrue(app.staticTexts["Superheroes"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.textFields["Buscar heroe..."].exists)
        XCTAssertTrue(app.staticTexts["Batman"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Superman"].exists)
        XCTAssertTrue(app.staticTexts["Power: 47"].exists)
        XCTAssertTrue(app.staticTexts["Power: 100"].exists)
    }

    @MainActor
    func testSuperheroListItemTapShowsDetail() throws {
        let app = launchApp(scenario: "populated")

        XCTAssertTrue(app.staticTexts["Batman"].waitForExistence(timeout: 4))
        app.staticTexts["Batman"].tap()

        XCTAssertTrue(app.staticTexts["Biografia"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Batman"].exists)
        XCTAssertTrue(app.staticTexts["Bruce Wayne"].exists)
        XCTAssertTrue(app.staticTexts["DC Comics"].exists)
        XCTAssertTrue(app.staticTexts["Inteligencia"].exists)
        XCTAssertTrue(app.staticTexts["Fuerza"].exists)
        XCTAssertTrue(app.staticTexts["Velocidad"].exists)
        XCTAssertTrue(app.staticTexts["Durabilidad"].exists)
        XCTAssertTrue(app.staticTexts["100"].exists)
    }

    @MainActor
    func testDetailEdgeSwipeBackReturnsToList() throws {
        let app = launchApp(scenario: "populated")

        XCTAssertTrue(app.staticTexts["Batman"].waitForExistence(timeout: 4))
        app.staticTexts["Batman"].tap()
        XCTAssertTrue(app.staticTexts["Biografia"].waitForExistence(timeout: 4))

        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: end)

        XCTAssertTrue(app.staticTexts["Superheroes"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Superman"].exists)
    }

    @MainActor
    func testEmptySearchShowsEmptyState() throws {
        let app = launchApp(scenario: "empty")

        XCTAssertTrue(app.staticTexts["No se encontraron heroes"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Prueba con otro nombre o publisher."].exists)
    }

    @MainActor
    func testSearchErrorShowsRetryAction() throws {
        let app = launchApp(scenario: "error")

        XCTAssertTrue(app.staticTexts["No se pudieron obtener superheroes"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["Reintentar"].exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            launchApp(scenario: "populated")
        }
    }

    @MainActor
    @discardableResult
    private func launchApp(scenario: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["SUPERHERO_UI_TESTING"] = "1"
        app.launchEnvironment["SUPERHERO_UI_TEST_SCENARIO"] = scenario
        app.launch()
        return app
    }
}
