# CLAUDE.md

Guidance for Claude Code when working in this repository (or any app cloned from it).

## Build & Development Commands

Prerequisites: `brew install xcodegen gettext`

```bash
cp config.env.example config.env   # First time only — edit with Team ID, Bundle ID, etc.
./generate.sh                       # Validates config, renders templates, runs XcodeGen, creates workspace
open <APP_NAME>.xcworkspace         # Open in Xcode
```

```bash
swift build --package-path Features                          # Verify SPM package compiles
swift test --package-path Features                           # Run package tests
swift format --in-place --recursive <APP_NAME> Features      # Format before committing
```

## Architecture

**TCA (The Composable Architecture)** iOS app with a modular Swift Package.

- **Entry point:** UIKit `AppDelegate`/`SceneDelegate` → creates `Store<AppStore.State, AppStore.Action>` → hosts `AppView` via `UIHostingController`
- **Root reducer** (`AppStore`) composes child features via `Scope` and `.ifLet`
- **Each feature module** follows the pattern: `*Store.swift` (TCA `@Reducer` with `@ObservableState`) + `*View.swift` (SwiftUI view)
- **TCA dependency clients** (e.g. `HapticClient`) follow the Interface/LiveKey/Mocks/Models pattern with `@DependencyClient`

### Reducer composition (AppStore — base layout)

```
AppStore
├── OnboardingStore   (.ifLet — optional, dismissed after onboarding)
├── HomeStore         (Scope)
└── SettingsStore     (Scope)
```

Add new features by appending Scope/`.ifLet` here and updating `AppView`'s tab list or presentation modifiers.

### Module dependency flow

```
AppFeature → OnboardingFeature, HomeFeature, SettingsFeature
All features → UIComponents, SharedResources
UIComponents → AppSchemas
AppSchemas → SQLiteData
```

## Key Modules

| Module | Purpose |
|---|---|
| `AppFeature` | Root reducer, app-level navigation, tab bar |
| `OnboardingFeature` | First-launch onboarding flow |
| `HomeFeature` | Home tab (skeleton — replace per app) |
| `SettingsFeature` | Settings tab: rate/share/privacy/terms, app version |
| `AppSchemas` | `AppTab`, DB bootstrap (empty migrator — add yours) |
| `UIComponents` | Shared SwiftUI components (`CardSurface`, `SectionTitle`, `CapsuleChip`, `GradientIconSquare`, etc.) |
| `SharedResources` | Bundled fonts (Inter family) and `AppFont` |

## Conventions

- **Swift 6.2**, platforms: iOS 17+, macOS 14+
- **Formatting:** 4-space indent, 120-char line limit (see `.swift-format`)
- **Naming:** PascalCase modules/types, camelCase methods/properties
- **Commits:** Short imperative subjects (`Add onboarding reducer`, `Fix workspace generation`)
- **SwiftPM image assets:** Always use an `Assets.xcassets` catalog (never loose image files) so `Image("name", bundle: .module)` works. Place at `Features/Sources/<Module>/Resources/Assets.xcassets/<name>.imageset/`. The target must declare `resources: [.process("Resources")]` in `Package.swift`.
- **`config.env`** is gitignored — never commit it. Update `config.env.example` when adding new required variables.
- **`<APP_NAME>.xcworkspace`** is generated — never edit by hand; re-run `./generate.sh`.

## Testing

`Features/Tests/AppFeatureTests/AppStoreTests.swift` shows the TCA `TestStore` pattern. When adding tests:
- Place at `Features/Tests/<ModuleName>Tests/`
- Name files after the subject: e.g. `HomeStoreTests.swift`
- Run with `swift test --package-path Features`
