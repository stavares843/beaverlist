import BeaverlistCases
import XCTest

final class BeaverlistCasesTests: XCTestCase {
  func testThePackageShipsAllThreeCaseFiles() {
    let cases = CaseLibrary.all
    XCTAssertTrue(cases.contains { $0.id.hasPrefix("inputs-") })
    XCTAssertTrue(cases.contains { $0.id.hasPrefix("unicode-") })
    XCTAssertTrue(cases.contains { $0.id.hasPrefix("markdown-") })
    XCTAssertGreaterThan(cases.count, 150)
  }

  func testValuesKeepTheirRealCharacters() {
    let tab = CaseLibrary.all.first { $0.title == "Tab character" }
    XCTAssertEqual(tab?.value, "before\tafter")
  }

  func testEveryGroupIsOneTheAppShows() {
    XCTAssertEqual(Set(CaseLibrary.groups(in: CaseLibrary.all)), Set(CaseLibrary.groupOrder))
  }
}
