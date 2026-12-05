import SwiftUI
import UIKit

/// A keyboard that types test inputs straight into the field you're testing,
/// in any app, without copying and switching apps.
final class KeyboardViewController: UIInputViewController {
  private var host: UIHostingController<KeyboardView>?

  private let globe = GlobeState()

  override func viewWillLayoutSubviews() {
    super.viewWillLayoutSubviews()
    // Only reliable once the view is in the hierarchy (Apple's keyboard template reads it here)
    globe.visible = needsInputModeSwitchKey
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    let view = KeyboardView(
      cases: CaseLibrary.load(bundle: Bundle(for: KeyboardViewController.self)),
      globe: globe,
      insert: { [weak self] text in self?.textDocumentProxy.insertText(text) },
      deleteBackward: { [weak self] in self?.textDocumentProxy.deleteBackward() },
      nextKeyboard: { [weak self] in self?.advanceToNextInputMode() }
    )
    let host = UIHostingController(rootView: view)
    host.view.backgroundColor = .clear
    host.view.translatesAutoresizingMaskIntoConstraints = false
    addChild(host)
    self.view.addSubview(host.view)
    NSLayoutConstraint.activate([
      host.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
      host.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
      host.view.topAnchor.constraint(equalTo: self.view.topAnchor),
      host.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
    ])
    // Slightly below required, so it doesn't fight the system's own height constraint
    let height = host.view.heightAnchor.constraint(equalToConstant: 280)
    height.priority = UILayoutPriority(999)
    height.isActive = true
    host.didMove(toParent: self)
    self.host = host
  }
}

/// Whether to show the globe key; updated by the controller during layout.
final class GlobeState: ObservableObject {
  @Published var visible = true
}

struct KeyboardView: View {
  let cases: [TestCase]
  @ObservedObject var globe: GlobeState
  let insert: (String) -> Void
  let deleteBackward: () -> Void
  let nextKeyboard: () -> Void

  @State private var group: String?
  @State private var lastInserted: String?

  private var shown: [TestCase] { CaseLibrary.filter(cases, query: "", group: group ?? CaseLibrary.groups(in: cases).first) }

  var body: some View {
    VStack(spacing: 6) {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 6) {
          ForEach(CaseLibrary.groups(in: cases), id: \.self) { name in
            let selected = name == (group ?? CaseLibrary.groups(in: cases).first)
            Button(name) { group = name }
              .font(.caption.weight(.semibold))
              .padding(.horizontal, 10)
              .padding(.vertical, 6)
              .foregroundStyle(selected ? Color.white : Color.primary)
              .background(selected ? Color.accentColor : Color(.secondarySystemBackground), in: Capsule())
          }
        }
        .padding(.horizontal, 8)
      }
      .padding(.top, 6)

      ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 6)], spacing: 6) {
          ForEach(shown) { item in
            Button {
              insert(item.value)
              lastInserted = item.title
            } label: {
              VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(.caption.weight(.semibold)).lineLimit(1)
                Text(CaseLibrary.visible(item.value))
                  .font(.system(.caption2, design: .monospaced))
                  .foregroundStyle(.secondary)
                  .lineLimit(1)
              }
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(8)
              .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
          }
        }
        .padding(.horizontal, 8)
      }

      HStack(spacing: 6) {
        if globe.visible {
          key(systemImage: "globe", label: "Next keyboard", action: nextKeyboard)
        }
        Text(lastInserted.map { "Inserted: \($0)" } ?? "Tap an input to type it")
          .font(.caption)
          .foregroundStyle(.secondary)
          .lineLimit(1)
          .frame(maxWidth: .infinity)
        key(systemImage: "space", label: "Space") { insert(" ") }
        key(systemImage: "delete.left", label: "Delete", action: deleteBackward)
        key(systemImage: "return", label: "Return") { insert("\n") }
      }
      .padding(.horizontal, 8)
      .padding(.bottom, 6)
    }
    .background(Color(.systemGroupedBackground))
  }

  private func key(systemImage: String, label: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Image(systemName: systemImage)
        .frame(width: 44, height: 36)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 6))
    }
    .buttonStyle(.plain)
    .accessibilityLabel(label)
  }
}
