import SwiftUI

extension Color {
  init(hex: UInt, opacity: Double = 1) {
    self.init(
      .sRGB,
      red: Double((hex >> 16) & 0xff) / 255,
      green: Double((hex >> 8) & 0xff) / 255,
      blue: Double(hex & 0xff) / 255,
      opacity: opacity
    )
  }
}

/// The four colour themes, kept from the first version of the app.
enum Theme: String, CaseIterable, Identifiable {
  case blueberryBlush, slateMist, mysticTwilight, sunsetBlaze

  var id: String { rawValue }

  var name: String {
    switch self {
    case .blueberryBlush: return "Blueberry Blush"
    case .slateMist: return "Slate Mist"
    case .mysticTwilight: return "Mystic Twilight"
    case .sunsetBlaze: return "Sunset Blaze"
    }
  }

  var colors: [Color] {
    switch self {
    case .blueberryBlush: return [.blue, .purple]
    case .slateMist: return [Color(hex: 0x4ECDC4), Color(hex: 0x556270)]
    case .mysticTwilight: return [Color(hex: 0x3a6186), Color(hex: 0x89253e)]
    case .sunsetBlaze: return [Color(hex: 0xd7263d), Color(hex: 0xf49d37)]
    }
  }

  var gradient: LinearGradient {
    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
  }

  var accent: Color { colors[1] }
}
