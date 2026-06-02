import AppSchemas
import SharedResources
import SwiftUI

#if canImport(UIKit)
    import UIKit
#endif

public struct CardSurface: View {
    let cornerRadius: CGFloat
    let fillColor: Color
    let strokeColor: Color
    let strokeWidth: CGFloat
    let shadow: Bool

    public init(
        cornerRadius: CGFloat = 20,
        fillColor: Color = .white,
        strokeColor: Color = Color(red: 0.90, green: 0.91, blue: 0.93),
        strokeWidth: CGFloat = 1,
        shadow: Bool = true
    ) {
        self.cornerRadius = cornerRadius
        self.fillColor = fillColor
        self.strokeColor = strokeColor
        self.strokeWidth = strokeWidth
        self.shadow = shadow
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(fillColor)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(strokeColor, lineWidth: strokeWidth)
            }
            .shadow(color: shadow ? Color.black.opacity(0.08) : .clear, radius: 18, x: 0, y: 10)
            .shadow(color: shadow ? Color.black.opacity(0.06) : .clear, radius: 6, x: 0, y: 3)
    }
}

public struct PillButtonStyle: ButtonStyle {
    let background: Color
    let foreground: Color
    let pressedOpacity: Double

    public init(background: Color, foreground: Color = .black, pressedOpacity: Double = 0.7) {
        self.background = background
        self.foreground = foreground
        self.pressedOpacity = pressedOpacity
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(foreground)
            .padding(.horizontal, 18)
            .frame(height: 34)
            .background(background.opacity(configuration.isPressed ? pressedOpacity : 1))
            .clipShape(Capsule())
    }
}

public struct CapsuleChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    public init(title: String, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFont.medium(size: 12))
                .foregroundStyle(isSelected ? .white : Color(red: 0.37, green: 0.39, blue: 0.43))
                .padding(.horizontal, 16)
                .frame(height: 34)
                .background(isSelected ? Color.black : Color.white)
                .overlay {
                    Capsule()
                        .stroke(isSelected ? Color.black : Color(red: 0.92, green: 0.92, blue: 0.93), lineWidth: 1)
                }
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

public struct GradientIconSquare: View {
    let colors: [Color]
    let symbol: String
    let size: CGFloat
    let foreground: Color

    public init(colors: [Color], symbol: String, size: CGFloat = 32, foreground: Color = .white) {
        self.colors = colors
        self.symbol = symbol
        self.size = size
        self.foreground = foreground
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: size / 3, style: .continuous)
            .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: symbol)
                    .font(AppFont.bold(size: size * 0.45))
                    .foregroundStyle(foreground)
            }
    }
}

public struct SectionTitle: View {
    let title: String
    let actionTitle: String?
    let action: (() -> Void)?

    public init(title: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        HStack {
            Text(title)
                .font(AppFont.bold(size: 13))
                .tracking(1)
                .foregroundStyle(Color(red: 0.10, green: 0.11, blue: 0.13))

            Spacer()

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(AppFont.medium(size: 12))
                        .foregroundStyle(Color(red: 1.0, green: 0.36, blue: 0.24))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

public struct GradientDot: View {
    let color: Color

    public init(color: Color) {
        self.color = color
    }

    public var body: some View {
        Circle()
            .fill(color)
            .frame(width: 6, height: 6)
    }
}

public struct ShadowedTabBar: View {
    let items: [TabItem]
    let selectedID: TabItem.ID
    let onSelect: (TabItem.ID) -> Void

    public struct TabItem: Identifiable, Hashable {
        public typealias ID = String

        public let id: ID
        public let icon: String
        public let title: String

        public init(id: ID, icon: String, title: String) {
            self.id = id
            self.icon = icon
            self.title = title
        }
    }

    public init(items: [TabItem], selectedID: TabItem.ID, onSelect: @escaping (TabItem.ID) -> Void) {
        self.items = items
        self.selectedID = selectedID
        self.onSelect = onSelect
    }

    public var body: some View {
        HStack(spacing: 12) {
            ForEach(items) { item in
                Button {
                    onSelect(item.id)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(AppFont.semiBold(size: 15))
                        Text(item.title)
                            .font(AppFont.medium(size: 9))
                    }
                    .foregroundStyle(selectedID == item.id ? .white : Color(red: 0.40, green: 0.40, blue: 0.44))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(selectedID == item.id ? Color(red: 0.16, green: 0.16, blue: 0.16) : Color.clear)
                    .overlay(alignment: .topTrailing) {
                        if selectedID == item.id {
                            Circle()
                                .fill(Color(red: 1.0, green: 0.36, blue: 0.24))
                                .frame(width: 6, height: 6)
                                .offset(x: -6, y: 6)
                        }
                    }
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(height: 65)
        .background(Color(red: 0.10, green: 0.10, blue: 0.10))
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(0.25), radius: 30, x: 0, y: 20)
    }
}
