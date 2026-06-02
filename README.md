# ios-base

VTN's iOS app template. TCA + modular SPM + XcodeGen scaffold, ready to fork for a new app.

## What you get

- SwiftUI · TCA (`@Reducer` + `@ObservableState`) · Swift 6.2 · iOS 17+
- Modular Swift Package (`Features/`) with: `AppFeature`, `OnboardingFeature`, `HomeFeature` (skeleton), `SettingsFeature`, `AppSchemas`, `UIComponents`, `SharedResources`
- XcodeGen project generation — `.xcodeproj` / `.xcworkspace` are not committed
- TCA dependency clients pre-wired: `HapticClient`, `PhotoGalleryClient`
- SQLite via pointfree `SQLiteData` (empty migrator — register your own)
- Bundled Inter font family + `AppFont` helper
- Sample TCA test target `AppFeatureTests`

Not included by default: Ads / IAP / Firebase / Adjust. Wrap them as TCA `@DependencyClient`s when an app needs them.

## Bootstrapping a new app from this template

```bash
git clone <this-repo> ~/Documents/VTN_iOS/<appname>
cd ~/Documents/VTN_iOS/<appname>
rm -rf .git && git init

cp config.env.example config.env
# Edit config.env: APP_NAME, BUNDLE_ID, DEVELOPMENT_TEAM, etc.

./generate.sh
open <APP_NAME>.xcworkspace
```

`generate.sh` will:
- Rename the `AIAssisstant/` skeleton folder to your `APP_NAME`.
- Render `Info.plist` from the template.
- Run XcodeGen to produce the `.xcodeproj`.
- Create an `.xcworkspace` containing the app project + the `Features` package.

## Prerequisites

```bash
brew install xcodegen gettext
```

## Common commands

```bash
./generate.sh                                              # regenerate after .yml or config changes
open <APP_NAME>.xcworkspace                                # open in Xcode
swift build --package-path Features                        # compile the SPM package outside Xcode
swift test  --package-path Features                        # run package tests
swift format --in-place --recursive <APP_NAME> Features    # format before committing
```

## Layout

```
ios-base/
├── config.env.example          # build-config template (copy to config.env)
├── generate.sh                 # XcodeGen pipeline (rename + envsubst + xcodegen)
├── AIAssisstant/               # iOS app shell — renamed to APP_NAME by generate.sh
│   ├── project.base.yml        # XcodeGen template
│   └── AIAssisstant/
│       ├── App/
│       │   ├── AppDelegate.swift
│       │   └── SceneDelegate.swift
│       └── Resources/
│           ├── Info.plist.template
│           └── Assets.xcassets/
└── Features/                   # Swift Package — all logic + UI
    ├── Package.swift
    ├── Sources/
    │   ├── AppFeature/         # root reducer, tab bar
    │   ├── OnboardingFeature/
    │   ├── HomeFeature/        # skeleton — replace with your app's home
    │   ├── SettingsFeature/
    │   ├── AppSchemas/         # AppTab, Database (empty migrator)
    │   ├── UIComponents/       # CardSurface, CapsuleChip, etc.
    │   └── SharedResources/    # fonts + AppFont
    └── Tests/
        └── AppFeatureTests/    # TCA TestStore sample
```

## Adding a new feature

1. Create `Features/Sources/<NewFeature>/<NewFeature>Store.swift` + `<NewFeature>View.swift`.
2. Add the target to `Features/Package.swift` (depend `ComposableArchitecture`, `SharedResources`, etc.).
3. Compose into `AppStore` with `Scope` (always-present) or `.ifLet` (optional/presented).
4. Mount the view from `AppView` via `store.scope(state:action:)`.

See `OnboardingFeature` / `SettingsFeature` for working examples.

## Adding an extension target (widget, share, etc.)

Drop a `target.yml` into a subdirectory under the app folder, e.g. `AIAssisstant/MyWidget/target.yml`. `generate.sh` auto-detects it and adds it as a dependency + scheme entry.

## What to do per app

- **`config.env`** — `APP_NAME`, `BUNDLE_ID`, `DEVELOPMENT_TEAM`, optional `DEV_PROVISIONING_PROFILE_SPECIFIER`, `DISPLAY_NAME`.
- **`SettingsStore.appID` / `appStoreURL` / `privacyURL` / `termsURL`** — set these at app startup (e.g. in `AppDelegate.application(_:didFinishLaunchingWithOptions:)`) before they're read.
- **`AppTab`** — add tabs as needed; update `AppStore.State` + `AppView` accordingly.
- **`Database.swift`** — register your migrations.
- **App icons + launch background** — replace `AIAssisstant/Resources/Assets.xcassets/{AppIcon,LaunchIcon,LaunchBackground,AccentColor}`.
- **Info.plist usage descriptions** — add `NSCameraUsageDescription` etc. to `Info.plist.template` only if your app needs them.

## VTN Ads + IAP stack

Not part of this base. When integrating, prefer wrapping `AdsManager`/`IAPManager` as TCA `@DependencyClient`s so reducers stay testable. See the global iOS playbook in `~/.claude/CLAUDE.md` for the canonical patterns (free-trial toggle, app-open-ad race, reward popup, etc.).
