import SwiftUI
import UIComponents

struct SettingsSectionView: View {
    let title: String
    let rows: [SettingsRowModel]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: title.uppercased())

            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    SettingsRowView(model: row)

                    if index < rows.count - 1 {
                        Divider()
                            .overlay(Color(red: 0.90, green: 0.91, blue: 0.93))
                            .padding(.leading, 48)
                    }
                }
            }
            .background(CardSurface(cornerRadius: 20, shadow: false))
        }
    }
}
