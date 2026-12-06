import Foundation

/// One input to paste into the app under test.
public struct TestCase: Identifiable, Hashable {
  public let id: String
  public let group: String
  public let title: String
  /// The exact text to paste: real tabs, line breaks, control and invisible characters.
  public let value: String
  /// What a correct app should do with it, when known.
  public let expect: String?
}

public enum CaseLibrary {
  /// Groups in the order the app shows them.
  public static let groupOrder = [
    "Characters", "Languages", "Security", "Formats", "Numbers and length",
    "Unicode: scripts", "Unicode: right to left", "Unicode: emoji", "Unicode: length and case",
    "Unicode: invisible and look-alike",
    "Markdown: syntax", "Markdown: script injection", "Markdown: data exfiltration", "Markdown: should stay as text",
  ]

  private struct Entry: Decodable {
    let group: String
    let title: String
    // inputs.json uses "value", the Unicode cases "text" and the Markdown cases "code"
    let value: String?
    let text: String?
    let code: String?
    let expect: String?
  }

  private static let unicodeGroups = [
    "scripts": "Unicode: scripts", "rtl": "Unicode: right to left", "emoji": "Unicode: emoji",
    "length": "Unicode: length and case", "invisible": "Unicode: invisible and look-alike",
  ]
  private static let markdownGroups = [
    "syntax": "Markdown: syntax", "xss": "Markdown: script injection",
    "exfil": "Markdown: data exfiltration", "inert": "Markdown: should stay as text",
  ]

  /// Loads every bundled case file. Files that are missing or unreadable are skipped.
  public static func load(bundle: Bundle = .main) -> [TestCase] {
    let sources: [(file: String, groups: [String: String])] = [
      ("inputs", [:]),
      ("unicode", unicodeGroups),
      ("markdown", markdownGroups),
    ]
    var cases: [TestCase] = []
    for source in sources {
      // The case files are copied as a "Cases" folder into the app and the keyboard
      guard let url = bundle.url(forResource: source.file, withExtension: "json", subdirectory: "Cases")
          ?? bundle.url(forResource: source.file, withExtension: "json"),
        let data = try? Data(contentsOf: url),
        let entries = try? JSONDecoder().decode([Entry].self, from: data)
      else { continue }
      for (index, entry) in entries.enumerated() {
        guard let value = entry.value ?? entry.text ?? entry.code else { continue }
        cases.append(
          TestCase(
            id: "\(source.file)-\(index)",
            group: source.groups[entry.group] ?? entry.group,
            title: entry.title,
            value: value,
            expect: entry.expect
          ))
      }
    }
    return cases
  }

  public static func filter(_ cases: [TestCase], query: String, group: String?) -> [TestCase] {
    cases.filter { item in
      (group == nil || item.group == group)
        && (query.isEmpty
          || item.title.localizedCaseInsensitiveContains(query)
          || item.value.localizedCaseInsensitiveContains(query)
          || item.group.localizedCaseInsensitiveContains(query))
    }
  }

  public static func groups(in cases: [TestCase]) -> [String] {
    let present = Set(cases.map(\.group))
    return groupOrder.filter(present.contains) + present.subtracting(groupOrder).sorted()
  }

  /// Shows invisible and control characters so the user can see what will be pasted.
  public static func visible(_ value: String) -> String {
    var out = ""
    for scalar in value.unicodeScalars {
      switch scalar.value {
      case 0x09: out += "⇥"
      case 0x0A: out += "↵"
      case 0x20: out += " "
      case 0x00...0x1F, 0x7F, 0x200B...0x200F, 0x202A...0x202E, 0x2066...0x2069, 0xFEFF, 0x00AD:
        out += String(format: "[U+%04X]", scalar.value)
      default: out.unicodeScalars.append(scalar)
      }
    }
    return out
  }
}

#if SWIFT_PACKAGE
extension CaseLibrary {
  /// Every case the package ships, in file order.
  public static let all: [TestCase] = load(bundle: .module)
}
#endif
