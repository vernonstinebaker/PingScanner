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
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5), "Settings button should be visible in toolbar")
        settingsButton.tap()

        let subnetsSegment = app.buttons["Saved Subnets"]
        if subnetsSegment.waitForExistence(timeout: 3) {
            subnetsSegment.tap()
        }
        let addSubnet = app.buttons["settings.addSubnet"]
        XCTAssertTrue(addSubnet.waitForExistence(timeout: 5), "Add Subnet button should exist")

        let settingsShot = XCTAttachment(screenshot: app.screenshot())
        settingsShot.name = "02-settings-subnets"
        settingsShot.lifetime = .keepAlways
        add(settingsShot)

        let aboutSegment = app.buttons["About"]
        if aboutSegment.waitForExistence(timeout: 3) {
            aboutSegment.tap()
            let versionLabel = app.descendants(matching: .any)["about.version"]
            XCTAssertTrue(versionLabel.waitForExistence(timeout: 3), "About version label should exist")
            let aboutShot = XCTAttachment(screenshot: app.screenshot())
            aboutShot.name = "02b-settings-about"
            aboutShot.lifetime = .keepAlways
            add(aboutShot)
        }

        let doneButton = app.buttons["Done"]
        if doneButton.exists { doneButton.tap() }
    }

    @MainActor
    func testEmptyAndErrorStates() throws {
        let emptyApp = XCUIApplication()
        emptyApp.launchArguments = ["--demo-empty"]
        emptyApp.launch()

        let scanButton = emptyApp.buttons["scanner.scanButton"]
        XCTAssertTrue(scanButton.waitForExistence(timeout: 5), "Scan button should appear in empty state")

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
