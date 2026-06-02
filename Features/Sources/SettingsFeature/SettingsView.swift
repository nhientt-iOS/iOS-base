import ComposableArchitecture
import SharedResources
import SwiftUI

public struct SettingsView: View {
    let store: StoreOf<SettingsStore>

    public init(store: StoreOf<SettingsStore>) {
        self.store = store
    }

    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Settings")
                        .font(AppFont.bold(size: 28))
                        .foregroundStyle(Color(red: 0.10, green: 0.10, blue: 0.10))

                    Text("Customize your experience")
                        .font(AppFont.medium(size: 14))
                        .foregroundStyle(Color(red: 0.47, green: 0.48, blue: 0.52))
                }

                SettingsSectionView(
                    title: "Support",
                    rows: [
                        .init(
                            icon: "star",
                            title: "Rate App",
                            action: { store.send(.rateAppTapped) }
                        ),
                        .init(
                            icon: "square.and.arrow.up",
                            title: "Share App",
                            action: { store.send(.shareAppTapped) }
                        ),
                        .init(
                            icon: "shield",
                            title: "Privacy Policy",
                            showsChevron: true,
                            action: { store.send(.privacyTapped) }
                        ),
                        .init(
                            icon: "doc.text",
                            title: "Terms of Service",
                            showsChevron: true,
                            action: { store.send(.termsTapped) }
                        ),
                    ]
                )

                SettingsSectionView(
                    title: "About",
                    rows: [
                        .init(
                            icon: "info.circle",
                            title: "App Version",
                            value: "\(store.appVersion) (\(store.buildNumber))"
                        )
                    ]
                )
            }
            .padding(.horizontal, 18)
            .padding(.top, 20)
            .padding(.bottom, 120)
        }
        .background(Color(red: 0.98, green: 0.98, blue: 0.98))
        .onAppear {
            store.send(.onAppear)
        }
    }
}

#Preview {
    SettingsView(
        store: Store(initialState: SettingsStore.State()) {
            SettingsStore()
        }
    )
}
