import SwiftUI
import UIKit

struct ContentView: View {
  let cases: [TestCase]
  @State private var query = ""
  @State private var group: String?
  @State private var copied: TestCase?
  @AppStorage("theme") private var themeName = Theme.mysticTwilight.rawValue

  init(cases: [TestCase] = CaseLibrary.load()) {
    self.cases = cases
  }

  private var theme: Theme { Theme(rawValue: themeName) ?? .mysticTwilight }
  private var results: [TestCase] { CaseLibrary.filter(cases, query: query, group: group) }

  var body: some View {
    NavigationStack {
      List {
        Section {
          GroupPicker(groups: CaseLibrary.groups(in: cases), selection: $group, tint: theme.accent)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
        ForEach(CaseLibrary.groups(in: results), id: \.self) { name in
          Section(name) {
            ForEach(results.filter { $0.group == name }) { item in
              CaseRow(item: item, theme: theme) { copy(item) }
            }
          }
        }
      }
      .listStyle(.insetGrouped)
      .overlay {
        if results.isEmpty {
          ContentUnavailableLabel(query: query)
        }
      }
      .searchable(text: $query, prompt: "Search \(cases.count) inputs")
      .navigationTitle("Beaverlist")
      .toolbar {
        Menu {
          ForEach(Theme.allCases) { option in
            Button {
              themeName = option.rawValue
            } label: {
              Label(option.name, systemImage: option == theme ? "checkmark" : "circle.fill")
            }
          }
        } label: {
          Image(systemName: "paintpalette")
        }
        .accessibilityLabel("Theme")
      }
      .safeAreaInset(edge: .bottom) {
        if let copied {
          Text("Copied: \(copied.title)")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(theme.gradient, in: Capsule())
            .padding(.bottom, 8)
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .accessibilityIdentifier("toast")
        }
      }
      .animation(.easeInOut(duration: 0.25), value: copied)
    }
    .tint(theme.accent)
  }

  private func copy(_ item: TestCase) {
    // The exact value, untrimmed: leading spaces, tabs and invisible characters are the point
    UIPasteboard.general.string = item.value
    UIImpactFeedbackGenerator(style: .light).impactOccurred()
    copied = item
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
      if copied == item { copied = nil }
    }
  }
}

struct CaseRow: View {
  let item: TestCase
  let theme: Theme
  let onCopy: () -> Void

  var body: some View {
    Button(action: onCopy) {
      VStack(alignment: .leading, spacing: 6) {
        Text(item.title)
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(.primary)
        Text(CaseLibrary.visible(item.value))
          .font(.system(.callout, design: .monospaced))
          .foregroundStyle(.white)
          .lineLimit(4)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.horizontal, 10)
          .padding(.vertical, 8)
          .background(theme.gradient, in: RoundedRectangle(cornerRadius: 10))
        if let expect = item.expect {
          Text(expect)
            .font(.caption)
            .foregroundStyle(.secondary)
        }
      }
      .padding(.vertical, 4)
    }
    .accessibilityHint("Copies the input")
  }
}

struct GroupPicker: View {
  let groups: [String]
  @Binding var selection: String?
  let tint: Color

  var body: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 8) {
        chip("All", selected: selection == nil) { selection = nil }
        ForEach(groups, id: \.self) { name in
          chip(name, selected: selection == name) { selection = name }
        }
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 4)
    }
  }

  private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Text(title)
        .font(.footnote.weight(.medium))
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .foregroundStyle(selected ? Color.white : Color.primary)
        .background(selected ? tint : Color(.secondarySystemGroupedBackground), in: Capsule())
    }
    .buttonStyle(.plain)
  }
}

struct ContentUnavailableLabel: View {
  let query: String
  var body: some View {
    VStack(spacing: 8) {
      Text("🦫").font(.system(size: 44))
      Text(query.isEmpty ? "No inputs" : "No inputs match “\(query)”")
        .font(.headline)
      Text("Try another word, or pick All.")
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
  }
}

#Preview {
  ContentView()
}
