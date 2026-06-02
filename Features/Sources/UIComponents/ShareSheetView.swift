#if canImport(UIKit)
    import SwiftUI
    import UIKit

    public struct ShareSheetView: UIViewControllerRepresentable {
        public let items: [Any]

        public init(items: [Any]) {
            self.items = items
        }

        public func makeUIViewController(context: Context) -> UIActivityViewController {
            UIActivityViewController(activityItems: items, applicationActivities: nil)
        }

        public func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
    }
#endif
