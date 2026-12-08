import SwiftUI

enum PlayerColor: String, CaseIterable, Identifiable {
    case yellow
    case blue

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .yellow: return Color(red: 0.93, green: 0.85, blue: 0.16)
        case .blue: return Color(red: 0.20, green: 0.50, blue: 0.98)
        }
    }

    var onColor: Color {
        switch self {
        case .yellow: return Color.black.opacity(0.85)
        case .blue: return Color.white
        }
    }

    var title: String {
        switch self {
        case .yellow: return "Yellow"
        case .blue: return "Blue"
        }
    }
}

enum Theme {
    static let opponent = Color(red: 0.55, green: 0.57, blue: 0.60)

    static func background(_ accent: Color) -> LinearGradient {
        LinearGradient(
            colors: [accent.opacity(0.18), Color(.systemBackground), Color(.systemBackground)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let card = Color(.secondarySystemBackground).opacity(0.7)
}
