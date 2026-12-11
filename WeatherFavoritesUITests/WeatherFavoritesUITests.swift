import XCTest

final class WeatherFavoritesUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func makeApp(reset: Bool, offline: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = ["-uitesting"]
        if reset { arguments.append("-resetData") }
        if offline { arguments.append("-simulateOffline") }
        app.launchArguments = arguments
        return app
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func attachScreenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval = 5) {
        let expectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == false"),
            object: element
        )
        XCTAssertEqual(XCTWaiter().wait(for: [expectation], timeout: timeout), .completed)
    }

    private func searchZlin(in app: XCUIApplication) {
        let addButton = element(app, "addCityButton")
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        let field = app.textFields["searchField"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("Zlin")
        element(app, "searchButton").tap()
    }

    private func addZlin(in app: XCUIApplication) {
        searchZlin(in: app)
        let result = element(app, "result-1")
        XCTAssertTrue(result.waitForExistence(timeout: 5))
        result.tap()
        waitUntilGone(app.textFields["searchField"])
    }

    func testFavoriteAndDeleteSurviveRestart() {
        let app = makeApp(reset: true)
        app.launch()
        XCTAssertTrue(app.staticTexts["Žádná oblíbená města"].waitForExistence(timeout: 5))
        attachScreenshot("1-prazdny-seznam")

        addZlin(in: app)
        XCTAssertTrue(app.staticTexts["Zlín"].waitForExistence(timeout: 5))
        attachScreenshot("2-po-pridani")

        app.terminate()
        let relaunched = makeApp(reset: false)
        relaunched.launch()
        XCTAssertTrue(
            relaunched.staticTexts["Zlín"].waitForExistence(timeout: 5),
            "Město po restartu zmizelo - data se neuložila natrvalo."
        )
        attachScreenshot("3-po-restartu-mesto-je")

        relaunched.cells.firstMatch.swipeLeft()
        let deleteButton = relaunched.buttons["Smazat"]
        if deleteButton.waitForExistence(timeout: 2) {
            deleteButton.tap()
        }
        waitUntilGone(relaunched.staticTexts["Zlín"])

        relaunched.terminate()
        let third = makeApp(reset: false)
        third.launch()
        XCTAssertTrue(
            third.staticTexts["Žádná oblíbená města"].waitForExistence(timeout: 5),
            "Smazané město se po restartu vrátilo."
        )
        attachScreenshot("4-po-restartu-mesto-neni")
    }

    func testOpenDetailShowsTemperature() {
        let app = makeApp(reset: true)
        app.launch()

        addZlin(in: app)
        let row = app.staticTexts["Zlín"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()

        XCTAssertTrue(
            element(app, "temperatureLabel").waitForExistence(timeout: 5),
            "Detail se neotevřel nebo chybí teplota. Obrazovka:\n\(app.debugDescription)"
        )
        XCTAssertTrue(
            element(app, "forecastTitle").waitForExistence(timeout: 5),
            "V detailu chybí předpověď na 7 dní."
        )
        attachScreenshot("5-detail-mesta")
    }

    func testOfflineShowsError() {
        let app = makeApp(reset: true, offline: true)
        app.launch()

        searchZlin(in: app)

        XCTAssertTrue(element(app, "searchError").waitForExistence(timeout: 5))
        attachScreenshot("6-chyba-bez-internetu")
    }
}
