import CoreText
import SwiftUI

public enum AppFont {

    nonisolated(unsafe) private static var registered = false

    public static func registerFonts() {
        guard !registered else { return }
        registered = true
        for name in [
            "Inter-Bold",
            "Inter-SemiBold",
            "Inter-Medium",
            "Inter-Regular",
            "PlayfairDisplay-Medium",
            "PlayfairDisplay-MediumItalic",
        ] {
            if let url = Bundle.module.url(forResource: name, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }

    // MARK: - Screen Scale Factor

    /// Reference design width (standard iPhone, e.g. iPhone 13/14/15).
    private static let referenceWidth: CGFloat = 375

    /// Minimum scale factor (smallest devices won't go below base sizes).
    private static let minScale: CGFloat = 1.0

    /// Maximum scale factor cap (prevents oversized text on iPad).
    private static let maxScale: CGFloat = 1.3

    /// Scale factor based on current screen width relative to the design reference.
    /// - iPhone SE (375pt) -> 1.0
    /// - iPhone 16 Pro (393pt) -> ~1.05
    /// - iPhone 16 Pro Max (430pt) -> ~1.15
    /// - iPad (768pt+) -> capped at 1.3
    public static var screenScaleFactor: CGFloat {
        #if canImport(UIKit)
            let screenWidth = MainActor.assumeIsolated { UIScreen.main.bounds.width }
            let factor = screenWidth / referenceWidth
            return min(max(factor, minScale), maxScale)
        #else
            return 1.0
        #endif
    }

    /// Applies screen scale factor to a base point size.
    private static func scaled(_ size: CGFloat) -> CGFloat {
        (size * screenScaleFactor).rounded(.toNearestOrEven)
    }

    // MARK: - Custom Size

    public static func bold(size: CGFloat, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        registerFonts()
        return .custom("Inter-Bold", size: scaled(size), relativeTo: textStyle)
    }

    public static func semiBold(size: CGFloat, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        registerFonts()
        return .custom("Inter-SemiBold", size: scaled(size), relativeTo: textStyle)
    }

    public static func medium(size: CGFloat, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        registerFonts()
        return .custom("Inter-Medium", size: scaled(size), relativeTo: textStyle)
    }

    public static func regular(size: CGFloat, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        registerFonts()
        return .custom("Inter-Regular", size: scaled(size), relativeTo: textStyle)
    }

    public static func serif(size: CGFloat, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        registerFonts()
        return .custom("PlayfairDisplay-Medium", size: scaled(size), relativeTo: textStyle)
    }

    public static func serifItalic(size: CGFloat, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        registerFonts()
        return .custom("PlayfairDisplay-MediumItalic", size: scaled(size), relativeTo: textStyle)
    }

    // MARK: - Fixed Size (opts out of Dynamic Type scaling)

    public static func bold(fixedSize: CGFloat) -> Font {
        registerFonts()
        return .custom("Inter-Bold", fixedSize: scaled(fixedSize))
    }

    public static func semiBold(fixedSize: CGFloat) -> Font {
        registerFonts()
        return .custom("Inter-SemiBold", fixedSize: scaled(fixedSize))
    }

    public static func medium(fixedSize: CGFloat) -> Font {
        registerFonts()
        return .custom("Inter-Medium", fixedSize: scaled(fixedSize))
    }

    public static func regular(fixedSize: CGFloat) -> Font {
        registerFonts()
        return .custom("Inter-Regular", fixedSize: scaled(fixedSize))
    }

    public static func serif(fixedSize: CGFloat) -> Font {
        registerFonts()
        return .custom("PlayfairDisplay-Medium", fixedSize: scaled(fixedSize))
    }

    public static func serifItalic(fixedSize: CGFloat) -> Font {
        registerFonts()
        return .custom("PlayfairDisplay-MediumItalic", fixedSize: scaled(fixedSize))
    }

    // MARK: - Text Styles

    public enum TextStyle {
        /// 32pt Bold — large titles, hero text
        case largeTitle
        /// 28pt Bold — screen titles
        case title
        /// 22pt SemiBold — section titles, dialog headings
        case title2
        /// 20pt SemiBold — navigation bar titles
        case title3
        /// 16pt SemiBold — prominent labels, button text
        case headline
        /// 14pt Medium — section headers, emphasized body
        case subheadline
        /// 14pt Regular — primary content text
        case body
        /// 12pt Regular — secondary content, descriptions
        case callout
        /// 12pt Medium — small emphasized labels
        case footnote
        /// 11pt Regular — tertiary info, timestamps
        case caption
        /// 10pt Regular — smallest text, badges
        case caption2
    }

    public static func textStyle(_ style: TextStyle) -> Font {
        registerFonts()
        switch style {
        case .largeTitle: return .custom("Inter-Bold", size: scaled(32), relativeTo: .largeTitle)
        case .title: return .custom("Inter-Bold", size: scaled(28), relativeTo: .title)
        case .title2: return .custom("Inter-SemiBold", size: scaled(22), relativeTo: .title2)
        case .title3: return .custom("Inter-SemiBold", size: scaled(20), relativeTo: .title3)
        case .headline: return .custom("Inter-SemiBold", size: scaled(16), relativeTo: .headline)
        case .subheadline: return .custom("Inter-Medium", size: scaled(14), relativeTo: .subheadline)
        case .body: return .custom("Inter-Regular", size: scaled(14), relativeTo: .body)
        case .callout: return .custom("Inter-Regular", size: scaled(12), relativeTo: .callout)
        case .footnote: return .custom("Inter-Medium", size: scaled(12), relativeTo: .footnote)
        case .caption: return .custom("Inter-Regular", size: scaled(11), relativeTo: .caption)
        case .caption2: return .custom("Inter-Regular", size: scaled(10), relativeTo: .caption2)
        }
    }
}
