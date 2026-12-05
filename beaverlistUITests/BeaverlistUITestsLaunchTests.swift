import XCTest

final class BeaverlistUITestsLaunchTests: XCTestCase {
  func testLaunch() {
    let app = XCUIApplication()
    app.launch()
    XCTAssertTrue(app.navigationBars["Beaverlist"].waitForExistence(timeout: 5))
  }
}
