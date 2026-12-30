import XCTest

final class PingScannerUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPopulatedFixtureFilterAndSettingsFlow() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--demo-fixtures"]
        app.launch()

        let list = app.descendants(matching: .any)["results.list"]
        XCTAssertTrue(list.waitForExistence(timeout: 5), "Results list should appear in demo fixtures mode")

        let footer = app.descendants(matching: .any)["summary.footer"]
        XCTAssertTrue(footer.waitForExistence(timeout: 5), "Summary footer should appear when results exist")

        let populatedScreenshot = XCTAttachment(screenshot: app.screenshot())
        populatedScreenshot.name = "01-populated"
        populatedScreenshot.lifetime = .keepAlways
        add(populatedScreenshot)

        let settingsButton = app.buttons["toolbar.settings"]
        if settingsButton.exists {
            settingsButton.tap()
            let addSubnet = app.buttons["settings.addSubnet"]
            if !addSubnet.exists {
                let subnetsSegment = app.buttons["Saved Subnets"]
                if subnetsSegment.exists { subnetsSegment.tap() }
            }
            let settingsShot = XCTAttachment(screenshot: app.screenshot())
            settingsShot.name = "02-settings"
            settingsShot.lifetime = .keepAlways
            add(settingsShot)

            let doneButton = app.buttons["Done"]
            if doneButton.exists { doneButton.tap() }
        }
    }

    @MainActor
    func testEmptyAndErrorStates() throws {
        let emptyApp = XCUIApplication()
        emptyApp.launchArguments = ["--demo-empty"]
        emptyApp.launch()

        let startButton = emptyApp.buttons["empty.startScan"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 5), "Empty state Start Scan button should appear")

        let emptyShot = XCTAttachment(screenshot: emptyApp.screenshot())
        emptyShot.name = "03-empty"
        emptyShot.lifetime = .keepAlways
        add(emptyShot)

        let errorApp = XCUIApplication()
        errorApp.launchArguments = ["--demo-error"]
        errorApp.launch()

        let errorBanner = errorApp.descendants(matching: .any)["scanner.errorBanner"]
        XCTAssertTrue(errorBanner.waitForExistence(timeout: 5), "Error banner should appear for oversized CIDR")

        let errorShot = XCTAttachment(screenshot: errorApp.screenshot())
        errorShot.name = "04-error"
        errorShot.lifetime = .keepAlways
        add(errorShot)
    }
}
