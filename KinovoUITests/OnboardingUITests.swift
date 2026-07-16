import XCTest

/// Smoke UI test: the app launches and presents the welcome experience.
final class OnboardingUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    func testAppLaunchesToWelcome() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Kinovo"].waitForExistence(timeout: 5))
    }
}
