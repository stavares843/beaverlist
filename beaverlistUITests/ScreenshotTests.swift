import XCTest

/// Captures the README screenshots. Not part of the normal test run (CI skips it).
/// Run it with the "Screenshots" workflow or from Xcode.
final class ScreenshotTests: XCTestCase {
  private var app: XCUIApplication!

  override func setUpWithError() throws {
    continueAfterFailure = false
    setAppearance(dark: false)
    app = XCUIApplication()
    app.launchArguments += ["-theme", "mysticTwilight"] // default theme, whatever was picked before
    app.launch()
  }

  override func tearDownWithError() throws {
    setAppearance(dark: false)
  }

  func testCaptureReadmeScreenshots() throws {
    // 1. The list, at the top.
    let search = app.searchFields.firstMatch
    XCTAssertTrue(search.waitForExistence(timeout: 10))
    sleep(1)
    capture("01-list")

    // 2. Security group, first row copied, toast visible.
    let chip = app.buttons["Security"].firstMatch
    XCTAssertTrue(chip.waitForExistence(timeout: 5))
    chip.tap()
    let row = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "SQL injection")).firstMatch
    XCTAssertTrue(row.waitForExistence(timeout: 5))
    row.tap()
    XCTAssertTrue(app.descendants(matching: .any)["toast"].waitForExistence(timeout: 2))
    usleep(400_000) // let the slide-in animation finish, toast stays 2.5 s
    capture("02-group-copied")

    // 3. Search results for "emoji" (back on All so every group is searched).
    app.buttons["All"].firstMatch.tap()
    search.tap()
    search.typeText("emoji")
    XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Emoji")).firstMatch.waitForExistence(timeout: 5))
    sleep(3) // wait for the earlier toast to go away
    capture("03-search")

    // 4. Dark mode list (needs the iOS 17+ appearance API).
    if #available(iOS 17.0, *) {
      app.terminate()
      setAppearance(dark: true)
      app.launch()
      XCTAssertTrue(app.searchFields.firstMatch.waitForExistence(timeout: 10))
      sleep(1)
      capture("04-dark")
    }
  }

  private func setAppearance(dark: Bool) {
    if #available(iOS 17.0, *) {
      XCUIDevice.shared.appearance = dark ? .dark : .light
    }
  }

  private func capture(_ name: String) {
    let attachment = XCTAttachment(screenshot: app.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}
