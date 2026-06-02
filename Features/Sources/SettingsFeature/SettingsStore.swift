import ComposableArchitecture
import Foundation
import HapticClient

#if canImport(UIKit)
    import UIKit
#endif

@Reducer
public struct SettingsStore: Sendable {
    @ObservableState
    public struct State: Equatable, Sendable {
        public var profileName: String
        public var profileEmail: String
        public var language: String
        public var currentPlan: String
        public var appVersion: String
        public var buildNumber: String

        public init(
            profileName: String = "",
            profileEmail: String = "",
            language: String = "English",
            currentPlan: String = "Free",
            appVersion: String = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
                ?? "1.0.0",
            buildNumber: String = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        ) {
            self.profileName = profileName
            self.profileEmail = profileEmail
            self.language = language
            self.currentPlan = currentPlan
            self.appVersion = appVersion
            self.buildNumber = buildNumber
        }
    }

    public enum Action: Sendable {
        case onAppear
        case profileTapped
        case languageTapped
        case currentPlanTapped
        case restorePurchasesTapped
        case rateAppTapped
        case shareAppTapped
        case helpTapped
        case privacyTapped
        case termsTapped
    }

    // Configure these per app. Override at app startup (e.g. AppDelegate) before
    // the user opens Settings — they're effectively launch-time constants.
    public nonisolated(unsafe) static var appID: String = "0000000000"
    public nonisolated(unsafe) static var appStoreURL: URL = URL(string: "https://apps.apple.com")!
    public nonisolated(unsafe) static var privacyURL: URL = URL(string: "https://example.com/privacy")!
    public nonisolated(unsafe) static var termsURL: URL = URL(string: "https://example.com/terms")!

    @Dependency(\.hapticClient) var hapticClient
    @Dependency(\.openURL) var openURL

    public init() {}

    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .none

            case .rateAppTapped:
                return .run { _ in
                    let url = URL(
                        string: "https://apps.apple.com/app/id\(Self.appID)?action=write-review"
                    )!
                    await openURL(url)
                }

            case .shareAppTapped:
                return .run { _ in
                    #if canImport(UIKit)
                        await MainActor.run {
                            let activityVC = UIActivityViewController(
                                activityItems: [Self.appStoreURL],
                                applicationActivities: nil
                            )
                            if let windowScene = UIApplication.shared.connectedScenes
                                .compactMap({ $0 as? UIWindowScene }).first,
                                let rootVC = windowScene.windows.first?.rootViewController
                            {
                                var presenter = rootVC
                                while let presented = presenter.presentedViewController {
                                    presenter = presented
                                }
                                activityVC.popoverPresentationController?.sourceView = presenter.view
                                presenter.present(activityVC, animated: true)
                            }
                        }
                    #endif
                }

            case .privacyTapped:
                return .merge(
                    .run { [hapticClient] _ in await hapticClient.impact(.light) },
                    .run { _ in await openURL(Self.privacyURL) }
                )

            case .termsTapped:
                return .merge(
                    .run { [hapticClient] _ in await hapticClient.impact(.light) },
                    .run { _ in await openURL(Self.termsURL) }
                )

            case .helpTapped:
                return .run { [hapticClient] _ in
                    await hapticClient.impact(.light)
                }

            case .profileTapped, .languageTapped, .currentPlanTapped,
                .restorePurchasesTapped:
                return .none
            }
        }
    }
}
