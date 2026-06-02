import Foundation

struct SettingsRowModel {
    let icon: String
    let title: String
    var value: String? = nil
    var showsChevron: Bool = false
    var action: (() -> Void)? = nil
}
