import Foundation

public enum AppTab: String, CaseIterable, Codable, Sendable, Equatable, Hashable, Identifiable {
    case home
    case settings

    public var id: Self { self }

    public var title: String {
        switch self {
        case .home: "Home"
        case .settings: "Settings"
        }
    }

    public var systemImage: String {
        switch self {
        case .home: "house"
        case .settings: "gearshape"
        }
    }
}
