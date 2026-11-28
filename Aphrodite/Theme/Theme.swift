import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 229, 140, 157)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct AphroditeTheme {
    let palette: AccentPalette
    let colorScheme: ColorScheme

    var accent: Color { Color(hex: palette.primaryHex) }
    var secondaryAccent: Color { Color(hex: palette.secondaryHex) }

    var background: Color {
        colorScheme == .dark ? Color(hex: "#0E0B14") : Color(hex: "#FAF6F8")
    }

    var surface: Color {
        colorScheme == .dark ? Color(hex: "#181322") : Color.white
    }

    var surfaceElevated: Color {
        colorScheme == .dark ? Color(hex: "#221C30") : Color(hex: "#F4ECF0")
    }

    var border: Color {
        colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)
    }

    var primaryText: Color {
        colorScheme == .dark ? Color(hex: "#F5EEF2") : Color(hex: "#261C24")
    }

    var secondaryText: Color {
        colorScheme == .dark ? Color(hex: "#9E93AD") : Color(hex: "#7A6A76")
    }

    var soloColor: Color { Color(hex: "#9D7CD8") }
    var coupleColor: Color { accent }
    var goldColor: Color { Color(hex: "#E8B87D") }

    var accentGradient: LinearGradient {
        LinearGradient(
            colors: [accent, secondaryAccent],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var subtleGlowGradient: LinearGradient {
        LinearGradient(
            colors: [accent.opacity(colorScheme == .dark ? 0.16 : 0.10), .clear],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

struct GlassCardModifier: ViewModifier {
    let theme: AphroditeTheme
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(theme.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(theme.border, lineWidth: 1)
                    )
                    .shadow(
                        color: theme.colorScheme == .dark ? Color.black.opacity(0.28) : Color.black.opacity(0.04),
                        radius: 12,
                        x: 0,
                        y: 6
                    )
            )
    }
}

extension View {
    func aphroditeCard(_ theme: AphroditeTheme, cornerRadius: CGFloat = 20, padding: CGFloat = 16) -> some View {
        modifier(GlassCardModifier(theme: theme, cornerRadius: cornerRadius, padding: padding))
    }
}

struct SelectableChip: View {
    let title: String
    var icon: String? = nil
    let isSelected: Bool
    let accent: Color
    let surface: Color
    let textColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(isSelected ? accent.opacity(0.22) : surface)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(isSelected ? accent : Color.gray.opacity(0.2), lineWidth: isSelected ? 1.2 : 0.8)
            )
            .foregroundColor(isSelected ? accent : textColor)
        }
        .buttonStyle(.plain)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : currentX, height: currentY + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX && currentX > bounds.minX {
                currentX = bounds.minX
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: ProposedViewSize(size))
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
