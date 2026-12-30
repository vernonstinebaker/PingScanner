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
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))

        let list = app.descendants(matching: .any)["results.list"]
        XCTAssertTrue(list.waitForExistence(timeout: 5), "Results list should appear in demo fixtures mode")

        let footer = app.descendants(matching: .any)["summary.footer"]
        XCTAssertTrue(footer.waitForExistence(timeout: 5), "Summary footer should appear when results exist")

        capture("01-populated", from: app)

        let settingsButton = app.buttons["toolbar.settings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5), "Settings button should be visible in toolbar")
        settingsButton.tap()

        let navTitle = app.navigationBars["Settings"]
        XCTAssertTrue(navTitle.waitForExistence(timeout: 5), "Settings sheet should open")
        capture("02a-settings-general", from: app)

        let subnetsSegment = app.buttons["Saved Subnets"]
        if subnetsSegment.waitForExistence(timeout: 3) {
            subnetsSegment.tap()
        }
        let addSubnet = app.buttons["settings.addSubnet"]
        XCTAssertTrue(addSubnet.waitForExistence(timeout: 5), "Add Subnet button should exist")
        capture("02b-settings-subnets", from: app)

        addSubnet.tap()
        let saveButton = app.buttons["preset.saveButton"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Preset editor sheet should open")
        capture("02c-preset-editor", from: app)
        let cancelButton = app.buttons["Cancel"]
        if cancelButton.exists { cancelButton.tap() }

        let aboutSegment = app.buttons["About"]
        XCTAssertTrue(aboutSegment.waitForExistence(timeout: 3), "About segment should exist")
        aboutSegment.tap()
        let versionLabel = app.descendants(matching: .any)["about.version"]
        XCTAssertTrue(versionLabel.waitForExistence(timeout: 3), "About version label should exist")
        capture("02d-settings-about", from: app)

        let doneButton = app.navigationBars["Settings"].buttons["Done"]
        if doneButton.exists && doneButton.isHittable {
            doneButton.tap()
        }
    }

    @MainActor
    func testFilterNoMatchEmptyAndErrorStates() throws {
        let emptyApp = XCUIApplication()
        emptyApp.launchArguments = ["--demo-empty"]
        emptyApp.launch()
        XCTAssertTrue(emptyApp.wait(for: .runningForeground, timeout: 5))

        let scanButton = emptyApp.buttons["scanner.scanButton"]
        XCTAssertTrue(scanButton.waitForExistence(timeout: 5), "Scan button should appear in empty state")
        capture("03-empty", from: emptyApp)

        let errorApp = XCUIApplication()
        errorApp.launchArguments = ["--demo-error"]
        errorApp.launch()
        XCTAssertTrue(errorApp.wait(for: .runningForeground, timeout: 5))

        let errorBanner = errorApp.descendants(matching: .any)["scanner.errorBanner"]
        XCTAssertTrue(errorBanner.waitForExistence(timeout: 5), "Error banner should appear for oversized CIDR")
        capture("04-error", from: errorApp)
    }

    @MainActor
    private func capture(_ name: String, from app: XCUIApplication) {
        sleep(1)
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
