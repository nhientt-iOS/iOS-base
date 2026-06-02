import AppSchemas
import ComposableArchitecture
import Foundation
import HapticClient
import HomeFeature
import OnboardingFeature
import SettingsFeature

@Reducer
public struct AppStore {
    @ObservableState
    public struct State: Equatable {
        public var onboarding: OnboardingStore.State?
        public var selectedTab: AppTab
        public var home: HomeStore.State
        public var settings: SettingsStore.State
        @Shared(.appStorage("hasSeenOnboarding")) public var hasSeenOnboarding: Bool = false

        public init(
            onboarding: OnboardingStore.State? = nil,
            selectedTab: AppTab = .home,
            home: HomeStore.State = HomeStore.State(),
            settings: SettingsStore.State = SettingsStore.State()
        ) {
            self.onboarding = onboarding
            self.selectedTab = selectedTab
            self.home = home
            self.settings = settings

            if onboarding == nil, hasSeenOnboarding == false {
                self.onboarding = OnboardingStore.State()
            }
        }
    }

    public enum Action: Sendable {
        case appAppeared
        case onboarding(OnboardingStore.Action)
        case selectTab(AppTab)
        case home(HomeStore.Action)
        case settings(SettingsStore.Action)
    }

    @Dependency(\.hapticClient) var hapticClient

    public init() {}

    public var body: some Reducer<State, Action> {
        Scope(state: \.home, action: \.home) {
            HomeStore()
        }

        Scope(state: \.settings, action: \.settings) {
            SettingsStore()
        }

        Reduce { state, action in
            switch action {
            case .appAppeared:
                return .none

            case .onboarding(.delegate(.completed)):
                state.$hasSeenOnboarding.withLock { $0 = true }
                state.onboarding = nil
                return .none

            case .selectTab(let tab):
                guard state.selectedTab != tab else { return .none }
                state.selectedTab = tab
                return .run { [hapticClient] _ in
                    await hapticClient.selectionChanged()
                }

            case .onboarding, .home, .settings:
                return .none
            }
        }
        .ifLet(\.onboarding, action: \.onboarding) {
            OnboardingStore()
        }
    }
}
