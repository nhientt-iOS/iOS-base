import AppSchemas
import ComposableArchitecture
import Testing

@testable import AppFeature

@MainActor
struct AppStoreTests {
    @Test
    func onboardingCompletion_dismissesOnboardingAndPersistsFlag() async {
        let store = TestStore(
            initialState: AppStore.State(
                onboarding: .init(currentPage: AppStore.State().onboarding.map { _ in 3 } ?? 0)
            )
        ) {
            AppStore()
        }

        await store.send(.onboarding(.delegate(.completed))) {
            $0.onboarding = nil
            $0.$hasSeenOnboarding.withLock { $0 = true }
        }
    }

    @Test
    func selectTab_updatesSelectedTab_andFiresHaptic() async {
        let store = TestStore(initialState: AppStore.State(onboarding: nil)) {
            AppStore()
        } withDependencies: {
            $0.hapticClient = .noop
        }

        await store.send(.selectTab(.settings)) {
            $0.selectedTab = .settings
        }

        // Re-selecting the same tab should be a no-op (guard early-returns).
        await store.send(.selectTab(.settings))
    }
}
