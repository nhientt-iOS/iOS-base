import ComposableArchitecture
import Foundation
import HapticClient

@Reducer
public struct HomeStore: Sendable {
    @ObservableState
    public struct State: Equatable, Sendable {
        public var title: String

        public init(title: String = "Home") {
            self.title = title
        }
    }

    public enum Action: Sendable {
        case onAppear
        case primaryButtonTapped
        case delegate(Delegate)

        public enum Delegate: Sendable, Equatable {
            case primaryButtonTapped
        }
    }

    @Dependency(\.hapticClient) var hapticClient

    public init() {}

    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .none

            case .primaryButtonTapped:
                return .merge(
                    .run { [hapticClient] _ in
                        await hapticClient.impact(.light)
                    },
                    .send(.delegate(.primaryButtonTapped))
                )

            case .delegate:
                return .none
            }
        }
    }
}
