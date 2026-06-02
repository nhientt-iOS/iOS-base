import ComposableArchitecture
import HapticClient
import SwiftUI

@Reducer
public struct OnboardingStore: Sendable {
    @ObservableState
    public struct State: Sendable, Equatable {
        public var currentPage: Int
        public static let totalPages = 4

        public init(currentPage: Int = 0) {
            self.currentPage = currentPage
        }
    }

    public enum Action: Sendable {
        case onAppear
        case pageSelected(Int)
        case getStartedTapped
        case delegate(Delegate)

        public enum Delegate: Sendable, Equatable {
            case completed
        }
    }

    @Dependency(\.hapticClient) var hapticClient

    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .none

            case .pageSelected(let index):
                let clamped = min(max(index, 0), State.totalPages - 1)
                guard clamped != state.currentPage else { return .none }
                state.currentPage = clamped
                return .run { [hapticClient] _ in
                    await hapticClient.impact(.light)
                }

            case .getStartedTapped:
                if state.currentPage >= State.totalPages - 1 {
                    return .merge(
                        .send(.delegate(.completed)),
                        .run { [hapticClient] _ in
                            await hapticClient.impact(.medium)
                        }
                    )
                }
                state.currentPage += 1
                return .run { [hapticClient] _ in
                    await hapticClient.impact(.medium)
                }

            case .delegate:
                return .none
            }
        }
    }

    public init() {}
}
