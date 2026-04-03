import SwiftUI

struct DesignSystem {
    // Colors (Untitled UI Inspired)
    static let background = Color(hex: "F9FAFB")
    static let card = Color.white
    static let primary = Color(hex: "6941C6")
    static let secondary = Color(hex: "F4EBFF")
    static let accent = Color(hex: "7F56D9")
    static let textPrimary = Color(hex: "101828")
    static let textSecondary = Color(hex: "667085")
    static let border = Color(hex: "E4E7EC")
    static let error = Color(hex: "F04438")
    static let success = Color(hex: "12B76A")
    
    // Typography
    static func heading(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static let body = Font.system(size: 16, weight: .regular, design: .rounded)
    static let caption = Font.system(size: 13, weight: .regular, design: .rounded)
    
    // Spacing
    static let spacingXS: CGFloat = 4
    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 16
    static let spacingL: CGFloat = 24
    static let spacingXL: CGFloat = 32
    
    // Corner Radius
    static let cardRadius: CGFloat = 16
    static let buttonRadius: CGFloat = 12
    static let fieldRadius: CGFloat = 10
    
    // Shadows
    static let cardShadow = Color.black.opacity(0.07)
}
