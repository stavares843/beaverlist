import XCTest

@testable import Beaverlist

final class CaseLibraryTests: XCTestCase {
  private let cases = CaseLibrary.load()

  private func value(_ title: String) -> String? {
    cases.first { $0.title == title }?.value
  }

  func testLoadsAllThreeCaseFiles() {
    XCTAssertTrue(cases.contains { $0.id.hasPrefix("inputs-") })
    XCTAssertTrue(cases.contains { $0.id.hasPrefix("unicode-") })
    XCTAssertTrue(cases.contains { $0.id.hasPrefix("markdown-") })
    XCTAssertGreaterThan(cases.count, 150)
  }

  // These used to be copied as the literal text "\t", " " and so on
  func testSpecialCharactersAreRealCharacters() {
    XCTAssertEqual(value("Tab character"), "before\tafter")
    XCTAssertEqual(value("Line break"), "line one\nline two")
    XCTAssertEqual(value("Em space (U+2003)"), "a\u{2003}b")
    XCTAssertEqual(value("Right-to-left override (U+202E)"), "file\u{202E}txt.exe")
    XCTAssertEqual(value("Bell control character (U+0007)"), "bell\u{07}")
    XCTAssertEqual(value("Emoji outside the BMP"), "😀")
  }

  func testLeadingAndTrailingSpacesAreKept() {
    XCTAssertEqual(value("Leading and trailing spaces"), "   spaces around   ")
  }

  func testInputsThatUsedToBreakTheParser() {
    XCTAssertEqual(value("URL, ftp scheme"), "ftp://example.com")
    XCTAssertEqual(value("CSV without spaces"), "John,Doe,25")
  }

  func testIdsAreUnique() {
    XCTAssertEqual(Set(cases.map(\.id)).count, cases.count)
  }

  func testSearchAndGroupFilter() {
    let japanese = CaseLibrary.filter(cases, query: "Japanese", group: nil)
    XCTAssertTrue(japanese.contains { $0.value == "こんにちは" })
    let security = CaseLibrary.filter(cases, query: "", group: "Security")
    XCTAssertFalse(security.isEmpty)
    XCTAssertTrue(security.allSatisfy { $0.group == "Security" })
    XCTAssertTrue(CaseLibrary.filter(cases, query: "zzz-no-match", group: nil).isEmpty)
  }

  func testGroupsFollowTheDisplayOrder() {
    let groups = CaseLibrary.groups(in: cases)
    XCTAssertEqual(groups.first, "Characters")
    XCTAssertTrue(groups.contains("Markdown: data exfiltration"))
  }

  func testVisibleShowsInvisibleCharacters() {
    XCTAssertEqual(CaseLibrary.visible("a\tb\nc"), "a⇥b↵c")
    XCTAssertEqual(CaseLibrary.visible("x\u{202E}y"), "x[U+202E]y")
    XCTAssertEqual(CaseLibrary.visible("é"), "é")
  }
}
