import SwiftUI

extension Color {
    static let matchBackground = Color(red: 0.96, green: 0.97, blue: 0.96)
    static let accept = Color(red: 0.08, green: 0.52, blue: 0.38)
    static let decline = Color(red: 0.76, green: 0.20, blue: 0.27)
    static let accent = Color(red: 0.04, green: 0.45, blue: 0.53)
}

extension LinearGradient {
    static let avatar = LinearGradient(
        colors: [
            Color(red: 0.04, green: 0.45, blue: 0.53),
            Color(red: 0.86, green: 0.42, blue: 0.45)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

