import SharedResources
import SwiftUI
import UIComponents

struct ProfileCardView: View {
    let name: String
    let email: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Circle()
                    .fill(Color(red: 0.94, green: 0.94, blue: 0.94))
                    .frame(width: 56, height: 56)
                    .overlay {
                        Image(systemName: "person.crop.circle")
                            .font(AppFont.regular(size: 28))
                            .foregroundStyle(Color(red: 0.47, green: 0.47, blue: 0.47))
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                        .font(AppFont.semiBold(size: 17))
                        .foregroundStyle(Color(red: 0.10, green: 0.10, blue: 0.10))

                    Text(email)
                        .font(AppFont.regular(size: 14))
                        .foregroundStyle(Color(red: 0.60, green: 0.60, blue: 0.60))
                }

                Spacer(minLength: 12)

                Image(systemName: "chevron.right")
                    .font(AppFont.semiBold(size: 14))
                    .foregroundStyle(Color(red: 0.72, green: 0.72, blue: 0.72))
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 21)
            .background(CardSurface(cornerRadius: 20, shadow: false))
        }
        .buttonStyle(.plain)
    }
}
