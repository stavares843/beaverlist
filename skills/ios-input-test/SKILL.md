---
name: ios-input-test
description: Test an iOS app's text fields through the UI. Finds the screens with text fields in a SwiftUI or UIKit project, writes a temporary XCUITest that types each Beaverlist input (special characters, right-to-left text, emoji, invisible characters, injection strings, broken formats, very long values) into each field and submits, runs it on the simulator, and reports crashes, alerts, values the field changed or cut, and inputs that should have been rejected. Use when someone asks to test or fuzz the text inputs, forms, sign-up, search or chat fields of an iOS app, or after changing validation on a screen with text fields.
---

# iOS input test

Does on the simulator what the Beaverlist app does by hand: put tricky text into every field and see what the app does with it.

The inputs are in `Cases/` at the root of this plugin: `inputs.json` (field inputs: `group`, `title`, `value`), `unicode.json` (`text`) and `markdown.json` (`code`). The test template is `InputTests.swift.template` next to this file.

## 1. Find the fields

Search the project for `TextField`, `SecureField`, `TextEditor`, `.searchable`, `UITextField`, `UITextView` and `UISearchBar`. For each one, write down:
- the screen and how a user reaches it from launch (taps, tabs, sheets), and anything that has to happen first such as signing in
- how to find it in a UI test: its `accessibilityIdentifier`, or else its placeholder or label
- how the user submits it (a button, return key, or nothing)
- what the code expects: length limits, allowed characters, validators, formatters, and where the value goes (local only, an API, a database)

If a field has no stable way to be found, propose adding an `accessibilityIdentifier` and ask before editing app code. Skip fields behind real payment, real messaging to other people, or production accounts; say which you skipped.

If the app needs a backend or a signed-in user to reach a screen, use the project's existing UI test setup (launch arguments, mock servers, test accounts) if there is one. Otherwise test only the screens that work offline and say so.

## 2. Pick the inputs

Use all of `inputs.json` and `unicode.json`. Add `markdown.json` only for fields whose text is later rendered as Markdown or rich text. For a quick run, take a few per group. Encode the chosen cases as a JSON array, base64 it, and put it in `{{CASES_BASE64}}`.

## 3. Write and run the test

Copy the template into the project's UI test target (create one if there is none, and say so) as `BeaverlistInputTests.swift`. Fill `{{TARGETS}}` with one `Target` per field: its name, how to find it, how to navigate to it from launch, and how to submit. Keep navigation as close as possible to what a user does.

Run only this test on a simulator:

```
xcodebuild test -scheme <AppScheme> -destination 'platform=iOS Simulator,name=<an available iPhone>' \
  -only-testing:<UITestTarget>/BeaverlistInputTests CODE_SIGNING_ALLOWED=NO
```

Each attempt prints a line `BEAVERLIST|field|input|result|detail` and saves a screenshot in the result bundle. Results: `ok`, `alert`, `crash`, `field-missing`.

## 4. Judge the results

For every field and input, decide:
- **Crash**: always a bug. Find the cause in the code (often force unwraps, `Int(...)!`, string indexing, regex or formatter code).
- **Field holds a different value**: expected for formatters and length limits; a bug if the field silently drops characters the user typed (emoji, accents, other scripts) or splits an emoji.
- **Accepted when it shouldn't be**: invisible characters, bidi controls or look-alikes in usernames and display names; values over the documented limit; malformed emails, dates, phone numbers or URLs in fields that need them valid.
- **Rejected when it shouldn't be**: real names in other scripts, apostrophes (O'Brien), accents, emoji in free text.
- **Unclear or generic errors**: "Something went wrong" instead of saying what is wrong with the input.
- **Layout**: check the screenshots of long values, right-to-left text and stacked marks for overflow, clipping and text over other elements.
- Injection strings (SQL, script tags) typed into a field are only a bug if the screen then shows them as markup or behaves differently; flag the code path to check on the server.

XCUITest can't type some characters (for example control characters) on every iOS version. When the field doesn't contain what was sent and the app didn't change it on purpose, report the input as "not typed" rather than as an app bug.

## 5. Report

One table per field:

| Input | Result | What happened |
|---|---|---|

Then the bugs, most serious first, each with the file and line to change and the fix. Mention screenshots by name.

Delete `BeaverlistInputTests.swift` at the end, unless the user wants to keep it as a regression test. Then keep it with a short list of inputs per field so it runs quickly.
