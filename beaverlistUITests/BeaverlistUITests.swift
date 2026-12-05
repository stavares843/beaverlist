import XCTest

final class BeaverlistUITests: XCTestCase {
  private var app: XCUIApplication!

  override func setUpWithError() throws {
    continueAfterFailure = false
    app = XCUIApplication()
    app.launch()
  }

  func testSearchFindsAnInput() {
    let search = app.searchFields.firstMatch
    XCTAssertTrue(search.waitForExistence(timeout: 5))
    search.tap()
    search.typeText("Japanese")
    XCTAssertTrue(app.buttons.containing(NSPredicate(format: "label CONTAINS 'Japanese'")).firstMatch.waitForExistence(timeout: 5))
  }

  func testSearchWithNoResults() {
    let search = app.searchFields.firstMatch
    XCTAssertTrue(search.waitForExistence(timeout: 5))
    search.tap()
    search.typeText("zzz-no-match")
    XCTAssertTrue(app.staticTexts["No inputs match “zzz-no-match”"].waitForExistence(timeout: 5))
  }

  func testTappingAnInputShowsTheToast() {
    let row = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Trademark symbol'")).firstMatch
    XCTAssertTrue(row.waitForExistence(timeout: 5))
    row.tap()
    XCTAssertTrue(app.staticTexts["toast"].waitForExistence(timeout: 3))
  }
}
