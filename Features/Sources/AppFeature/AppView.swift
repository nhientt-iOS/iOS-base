import AppSchemas
import ComposableArchitecture
import HapticClientLive
import HomeFeature
import OnboardingFeature
import SettingsFeature
import SharedResources
import SwiftUI

public struct AppView: View {
    @Bindable var store: StoreOf<AppStore>

    public init(store: StoreOf<AppStore>) {
        self.store = store
    }

    public var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            if let onboardingStore = store.scope(state: \.onboarding, action: \.onboarding) {
                OnboardingView(store: onboardingStore)
                    .transition(
                        .asymmetric(
                            insertion: .opacity,
                            removal: .opacity
                                .combined(with: .scale(scale: 1.06, anchor: .center))
                        )
                    )
                    .zIndex(1)
            } else {
                shellView
                    .transition(
                        .asymmetric(
                            insertion: .opacity
                                .combined(with: .scale(scale: 1.04, anchor: .center)),
                            removal: .opacity
                        )
                    )
            }
        }
        .animation(.smooth(duration: 0.5), value: store.onboarding == nil)
        .onAppear {
            AppFont.registerFonts()
            store.send(.appAppeared)
        }
    }

    private var selectedTabBinding: Binding<AppTab> {
        Binding(
            get: { store.selectedTab },
            set: { store.send(.selectTab($0)) }
        )
    }

    private var shellView: some View {
        ZStack {
            Color(red: 0.98, green: 0.98, blue: 0.98)
                .ignoresSafeArea()

            TabView(selection: selectedTabBinding) {
                HomeView(store: store.scope(state: \.home, action: \.home))
                    .tabItem {
                        Label(AppTab.home.title, systemImage: AppTab.home.systemImage)
                    }
                    .tag(AppTab.home)

                SettingsView(store: store.scope(state: \.settings, action: \.settings))
                    .tabItem {
                        Label(AppTab.settings.title, systemImage: AppTab.settings.systemImage)
                    }
                    .tag(AppTab.settings)
            }
        }
    }
}

#Preview {
    AppView(
        store: Store(initialState: AppStore.State()) {
            AppStore()
        }
    )
}
