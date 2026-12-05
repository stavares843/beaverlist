// Generated from skills/ios-input-test/InputTests.swift.template for Beaverlist's own search field,
// so CI checks that the template compiles and runs. Temporary UI test:
// types every Beaverlist input into the app's text fields and records what happens.
// Placeholders in {{double braces}} are filled in by the skill.

import XCTest

final class BeaverlistInputTests: XCTestCase {
  struct Case: Decodable {
    let group: String
    let title: String
    let value: String?
    let text: String?
    let code: String?
    var input: String { value ?? text ?? code ?? "" }
  }

  /// The selected cases as base64-encoded JSON, so any character survives the Swift source.
  static let casesBase64 = "W3siZ3JvdXAiOiAiQ2hhcmFjdGVycyIsICJ0aXRsZSI6ICJBY2NlbnRlZCBsZXR0ZXJzIiwgInZhbHVlIjogIsOpLCDDsSwgYW5kIMOlIn0sIHsiZ3JvdXAiOiAiQ2hhcmFjdGVycyIsICJ0aXRsZSI6ICJFbW9qaSIsICJ2YWx1ZSI6ICLwn42jIn0sIHsiZ3JvdXAiOiAiQ2hhcmFjdGVycyIsICJ0aXRsZSI6ICJSaWdodC10by1sZWZ0IG92ZXJyaWRlIChVKzIwMkUpIiwgInZhbHVlIjogImZpbGXigK50eHQuZXhlIn0sIHsiZ3JvdXAiOiAiTGFuZ3VhZ2VzIiwgInRpdGxlIjogIkFyYWJpYyIsICJ2YWx1ZSI6ICLYp9mE2LnYsdio2YrYqSJ9LCB7Imdyb3VwIjogIlNlY3VyaXR5IiwgInRpdGxlIjogIlNRTCBpbmplY3Rpb24iLCAidmFsdWUiOiAiMSc7IERST1AgVEFCTEUgdXNlcnM7IC0tIn0sIHsiZ3JvdXAiOiAiTnVtYmVycyBhbmQgbGVuZ3RoIiwgInRpdGxlIjogIlZlcnkgbG9uZyBmaWxlIG5hbWUiLCAidmFsdWUiOiAiYV92ZXJ5X2xvbmdfZmlsZV9uYW1lX3RoYXRfZ29lc19vbl9hbmRfb25fYW5kX29uX3dlbGxfcGFzdF90aGVfdHdvX2h1bmRyZWRfYW5kX2ZpZnR5X2ZpdmVfY2hhcmFjdGVyX2xpbWl0X3RoYXRfbW9zdF9maWxlX3N5c3RlbXNfYWxsb3dfZm9yX2Ffc2luZ2xlX25hbWVfc29fdGhhdF9zYXZpbmdfb3JfdXBsb2FkaW5nX2l0X3Nob3VsZF9mYWlsX29yX2JlX3RydW5jYXRlZF9pbl9hX2NsZWFyX2FuZF9wcmVkaWN0YWJsZV93YXlfYnlfdGhlX2FwcC50eHQifV0="

  /// One entry per field to test: a name for the report, how to get there, and how to submit.
  struct Target {
    let name: String
    let field: (XCUIApplication) -> XCUIElement
    let navigate: (XCUIApplication) -> Void
    let submit: ((XCUIApplication) -> Void)?
  }

  static let targets: [Target] = [
    Target(
      name: "Search",
      field: { $0.searchFields.firstMatch },
      navigate: { _ in },
      submit: nil
    ),
    // Example:
    // Target(
    //   name: "Sign up / Username",
    //   field: { $0.textFields["username"] },
    //   navigate: { $0.buttons["Create account"].tap() },
    //   submit: { $0.buttons["Continue"].tap() }
    // ),
  ]

  private func report(_ target: String, _ title: String, _ result: String, _ detail: String = "") {
    // One parseable line per attempt; the skill reads these from the xcodebuild log
    let clean = detail.replacingOccurrences(of: "\n", with: "\\n").replacingOccurrences(of: "|", with: "/")
    print("BEAVERLIST|\(target)|\(title)|\(result)|\(clean)")
  }

  func testEveryInputInEveryField() throws {
    let data = try XCTUnwrap(Data(base64Encoded: Self.casesBase64))
    let cases = try JSONDecoder().decode([Case].self, from: data)
    XCTAssertFalse(Self.targets.isEmpty, "No targets: the skill should list the fields to test")

    for target in Self.targets {
      for item in cases {
        let app = XCUIApplication()
        app.launchArguments += ["-BeaverlistInputTest"]
        app.launch()
        target.navigate(app)

        let field = target.field(app)
        guard field.waitForExistence(timeout: 5) else {
          report(target.name, item.title, "field-missing")
          continue
        }
        field.tap()
        field.typeText(item.input)
        let typed = (field.value as? String) ?? ""

        if let submit = target.submit {
          submit(app)
        }
        // Give the app a moment to react, then look at what happened
        sleep(1)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "\(target.name) - \(item.title)"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        if app.state != .runningForeground {
          report(target.name, item.title, "crash", "app state \(app.state.rawValue)")
          continue
        }
        let alert = app.alerts.firstMatch
        let alertText = alert.exists ? alert.label : ""
        let note = typed == item.input ? "" : "field holds: \(typed)"
        report(target.name, item.title, alert.exists ? "alert" : "ok", [alertText, note].filter { !$0.isEmpty }.joined(separator: "; "))
      }
    }
  }
}
