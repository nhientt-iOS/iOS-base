import SharedResources
import SwiftUI

struct SettingsRowView: View {
    let model: SettingsRowModel

    var body: some View {
        Group {
            if let action = model.action {
                Button(action: action) {
                    content
                }
                .buttonStyle(.plain)
            } else {
                content
            }
        }
    }

    private var content: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(red: 0.95, green: 0.95, blue: 0.96))
                .frame(width: 32, height: 32)
                .overlay {
                    Image(systemName: model.icon)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color(red: 0.47, green: 0.48, blue: 0.52))
                }

            Text(model.title)
                .font(AppFont.bold(size: 13))
                .foregroundStyle(Color(red: 0.10, green: 0.10, blue: 0.10))

            Spacer(minLength: 12)

            if let value = model.value {
                Text(value)
                    .font(AppFont.medium(size: 13))
                    .foregroundStyle(Color(red: 0.60, green: 0.60, blue: 0.60))
            }

            if model.showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(red: 0.76, green: 0.76, blue: 0.76))
            }
        }
        .padding(.horizontal, 15)
        .frame(height: 56)
        .contentShape(.rect)
    }
}
