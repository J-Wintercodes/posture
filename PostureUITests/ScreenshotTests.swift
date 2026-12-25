import XCTest

/// Walks through the app in the Simulator and keeps a picture of every
/// screen, for the README. Not part of the normal test run: it has its own
/// scheme ("Screenshots") and its own workflow.
///
/// The data is made up: the debug build's sample week and the scripted desk
/// scene that stands in for the AirPods in the Simulator.
final class ScreenshotTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = true
        // Skips onboarding and the questions that would cover the screen.
        // UserDefaults reads launch arguments first; <hex> is plist data.
        let settings = """
        {"onboardingDone":true,"askedForName":true,"calendarEnabled":false,\
        "painCheckEnabled":false,"autoStudy":false,"coachLanguage":"en","seenLockHint":true}
        """
        let hex = Data(settings.utf8).map { String(format: "%02x", $0) }.joined()
        app.launchArguments = ["-posture.settings.v1", "<\(hex)>"]
    }

    func testScreens() {
        app.launch()
        allowSystemAlerts()
        loadSampleWeek()

        app.buttons["Insights"].tap()
        capture("insights")
        app.buttons["Routines"].tap()
        capture("routines")
        app.buttons["Journal"].tap()
        capture("journal")
        app.buttons["Home"].tap()
        capture("home")

        let track = app.buttons["Track posture with AirPods"]
        scroll(to: track)
        track.tap()
        allowSystemAlerts()
        // Long enough for the session to count as sitting.
        sleep(40)
        capture("live")
    }

    private func loadSampleWeek() {
        app.buttons["Profile and settings"].firstMatch.tap()
        let load = app.buttons["Load a sample week"]
        scroll(to: load)
        load.tap()
        app.swipeDown(velocity: .fast)
        let close = app.buttons["Close"]
        for _ in 0..<12 where !close.isHittable { app.swipeDown(velocity: .fast) }
        if close.exists { close.tap() }
    }

    private func scroll(to element: XCUIElement) {
        for _ in 0..<15 where !(element.exists && element.isHittable) { app.swipeUp() }
    }

    private func allowSystemAlerts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for _ in 0..<3 {
            let alert = springboard.alerts.firstMatch
            guard alert.waitForExistence(timeout: 3) else { return }
            let allow = ["Allow While Using App", "Allow", "OK"].map { alert.buttons[$0] }.first { $0.exists }
            (allow ?? alert.buttons.firstMatch).tap()
        }
    }

    private func capture(_ name: String) {
        sleep(2)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
