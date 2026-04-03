//
//  SharedComponents.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import SwiftUI

// MARK: - Logo View
struct LogoView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "b7c9d7"),
                            Color(hex: "eaf0f6")
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 100, height: 100)
                .shadow(color: Color.black.opacity(0.10), radius: 12, x: 0, y: 6)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 1)
                )

            // Use your custom dove logo image asset. Add it to Assets.xcassets as "DoveLogo"
            Image("DoveLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .opacity(0.93)
        }
        .padding(8)
    }
}

// MARK: - Verse Card
struct VerseCard: View {
    let verse: String
    let reference: String

    var body: some View {
        VStack(spacing: 12) {
            Text(verse)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color(hex: "3b5f7c"))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Text(reference)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(hex: "7a8fa6"))
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(hex: "F5F6FA"))
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}

// MARK: - Guidance Card
struct GuidanceCard: View {
    var commandment: String
    var scripture: String
    var reference: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(commandment)
                .textStyle(size: 20, weight: .bold, color: Color(hex: "2D3436"))

            Text(reference)
                .textStyle(size: 15, weight: .semibold, color: Color(hex: "74B9FF"))

            Text(scripture)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "2D3436"))
                .italic()
                .padding()
                .cardStyle(backgroundColor: Color(hex: "F5F6FA"), cornerRadius: 16, shadowRadius: 4)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(24, corners: [.topLeft, .topRight])
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: -4)
        .overlay(
            RoundedCorner(radius: 24, corners: [.topLeft, .topRight])
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
    }
}

// MARK: - Verse Detail View
struct VerseDetailView: View {
    let verse: String
    let reference: String
    @Binding var isPresented: Bool
    var onMemorize: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            // Header
            HStack {
                Spacer()
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(DesignSystem.textSecondary)
                }
            }
            .padding()

            // Verse Content
            ScrollView {
                VStack(spacing: 24) {
                    Text(verse)
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Text(reference)
                        .font(.headline)
                        .foregroundColor(DesignSystem.primary)
                }
                .padding(.bottom, 30)
            }

            // Action Buttons
            HStack(spacing: 16) {
                Button(action: {
                    // Share functionality would go here
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(DesignSystem.card)
                    .cornerRadius(12)
                }

                Button(action: onMemorize) {
                    HStack {
                        Image(systemName: "bookmark.fill")
                        Text("Memorize")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(DesignSystem.primary)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .background(DesignSystem.background)
        .cornerRadius(20)
        .shadow(radius: 20)
        .padding()
    }
}

// MARK: - Rounded Corner Shape
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - View Extensions
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }

    // Helper function to apply card styling
    func cardStyle(backgroundColor: Color = .white, cornerRadius: CGFloat = 16, shadowRadius: CGFloat = 8) -> some View {
        let background = RoundedRectangle(cornerRadius: cornerRadius)
            .fill(backgroundColor)
            .shadow(color: Color.black.opacity(0.1), radius: shadowRadius, x: 0, y: 4)
        return self.background(background)
    }

    // Helper function to apply text styling
    func textStyle(size: CGFloat, weight: Font.Weight, color: Color) -> some View {
        let font = Font.system(size: size, weight: weight)
        return self.font(font).foregroundColor(color)
    }
}

// MARK: - Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
