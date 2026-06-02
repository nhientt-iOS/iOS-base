// MARK: - Animation Design Tokens
//
// Shared SwiftUI Animation tokens used across every feature module. Every
// `.animation(_:value:)` call site and every `store.send(_, animation:)`
// dispatch should reach for one of these instead of an inline literal —
// only edit the curves here, never at the call site.
//
// Calibration target: "typical iOS app feel", ease-dominant house style.

import SwiftUI

extension Animation {

    /// Fast, snappy ease for tiny state flips and micro-interactions.
    ///
    /// Use for: button press states, badge color changes, model picker
    /// confirmation, small opacity shifts (≤10%), icon rotations, selection
    /// glows. Calibrated to feel responsive without flashing past the eye.
    ///
    /// Duration: 0.18s
    public static let appEmphasized: Animation = .easeInOut(duration: 0.18)

    /// Default layout-change ease. When in doubt, use this.
    ///
    /// Use for: conditional view insertion/removal, expand/collapse,
    /// tab changes, most `.transition(...)` pairings, card selection,
    /// toolbar shifts. Matches Apple HIG's default transition feel.
    ///
    /// Duration: 0.25s
    public static let appStandard: Animation = .easeInOut(duration: 0.25)

    /// Physical spring for gesture-driven momentum.
    ///
    /// Use for: drag release, swipe-to-dismiss, reorder settle,
    /// pull-to-refresh rebound. Any interaction where the user's finger
    /// was just on the screen and they released. Moderate bounce — not
    /// cartoonish, not flat.
    ///
    /// Response: 0.4, damping fraction: 0.7
    public static let appSpring: Animation = .spring(response: 0.4, dampingFraction: 0.7)

    /// Deliberate, slow ease for once-per-session reveals.
    ///
    /// Use for: onboarding page crossfades, empty state illustration
    /// fades, post-login welcome, splash-to-home transitions. Long
    /// enough to read as intentional, short enough to not feel sluggish.
    ///
    /// Duration: 0.45s
    public static let appSlow: Animation = .easeInOut(duration: 0.45)

    /// Smooth, subtly bouncy content pivot.
    ///
    /// Use for: screen-switch ZStacks (Studio create→processing→result),
    /// segmented tab content swaps (History chats↔creations), and filter
    /// chip selections that cross-fade their result list (Home assistant
    /// category). The soft overshoot reads as responsive without feeling
    /// like a physical spring — pick this when the content "pivots" rather
    /// than "moves".
    ///
    /// Curve: .smooth(duration: 0.55, extraBounce: 0.12)
    public static let appBouncy: Animation = .smooth(duration: 0.55, extraBounce: 0.12)
}
