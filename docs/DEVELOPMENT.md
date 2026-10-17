# Lexomasticon: Development Guide

Developer-only notes for building, testing and shipping the iPad app. The
client-facing settings map is `docs/SETTINGS_GUIDE.md`.

The client's files (`README.md`, `test-file-01.md` … `test-file-21.md`,
`text-file-22.md`) stay at the repo root, unmodified.

## 1. Toolchain record

| Tool | Required | Recorded (2026-10-16) |
|---|---|---|
| Flutter | current stable, **3.38 or newer** (UIScene templates) | `3.41.6` • channel stable • framework rev `db50e20168` (2026-03-25) |
| Dart | bundled with Flutter (≥ 3.10) | `3.11.4` |
| Xcode | **26 or newer** (required for App Store Connect uploads) | `Xcode 27.0` • build `27A266a` |

`environment.flutter` in `pubspec.yaml` is pinned to `">=3.41.6"` (the recorded
version).

Xcode 27 note: it rejects the template's iOS 13.0 deployment target (supported
range starts at 15.0); `tool/ios_setup.sh` raises the project level to 15.0.
Xcode's recommended settings then set the targets to
`$(RECOMMENDED_IPHONEOS_DEPLOYMENT_TARGET)` (17.0 on Xcode 27). This Xcode ships
no Simulator GUI, so simulators run headless (`xcrun simctl boot …`).

## 2. First-time setup on the Mac (run once, in order)

```bash
# 0. Toolchain – record both outputs in section 1 above; then tighten the
#    pubspec environment.flutter lower bound to this version
flutter --version          # current stable, >= 3.38
xcodebuild -version        # 26 or newer

# 1. Branch (already created with the M1 code)
cd ~/path/to/lexomasticon && git checkout feature/m1-master-canvas

# 2. iOS scaffold in a scratch dir (never `flutter create .` on the repo)
[ -d ios ] && { echo "ios/ already exists – stop"; exit 1; }
rm -rf /tmp/lexo_scaffold
flutter create --platforms=ios --org com.lexomasticon --project-name lexomasticon --empty /tmp/lexo_scaffold
cp -R /tmp/lexo_scaffold/ios ./ios
cp /tmp/lexo_scaffold/.metadata /tmp/lexo_scaffold/.gitignore ./

# 3. One-shot iOS patch, then verify display name = Lexomasticon and 4 iPad
#    orientations in the printout
bash tool/ios_setup.sh

# 4. Deps, format, analyze, test
flutter pub get
dart format lib test
flutter analyze            # expect: No issues found!
flutter test               # expect: All tests passed!

# 5. One-time Xcode steps
open ios/Runner.xcworkspace
#   Runner > Signing & Capabilities > Team = your team
#   Runner > General > Supported Destinations: iPad only (verify)
#   (Launch screen background #1C1F24 is already set in LaunchScreen.storyboard)

# 6. Run
flutter run -d "iPad Pro 11-inch (M5)"       # simulator; rotate Cmd+←/→, toggle software keyboard Cmd+K
flutter run --release -d <physical-ipad-id>

# 7. Commit platform files + lockfile
git add ios .metadata .gitignore pubspec.lock && git commit

# 8. TestFlight (see section 5)
flutter build ipa --release
open build/ios/ipa                            # upload via Transporter or Xcode Organizer
```

Fix analyzer issues in code. `// ignore:` is allowed only with a written reason.

Never commit `android/`, `web/`, `macos/`, `linux/`, `windows/`, the template's
`lib/main.dart` or `test/widget_test.dart` (the scratch-dir scaffold keeps them
out of the repo). The repo's interim `.gitignore` is replaced by the scaffold's
in step 2.

## 3. iOS project settings

| Item | Value | Where |
|---|---|---|
| Device family | iPad only, `TARGETED_DEVICE_FAMILY = 2` | `tool/ios_setup.sh` |
| Bundle id | `com.kivaragroup.lexomasticon` (tests: `com.kivaragroup.lexomasticon.RunnerTests`); Phase 1 test builds ship from the Kivara Group team (`5FCK7KFGT9`). `com.lexomasticon.app` was already taken on Apple's side. | `tool/ios_setup.sh` |
| Display name | `Lexomasticon` | template default; verified by the script's printout |
| Minimum iOS | `17.0` (Xcode 27's recommended target; project level 15.0) | Xcode recommended settings + `tool/ios_setup.sh` |
| Orientations | all four on iPad (template default) | verified by the script's printout |
| Multitasking | `UIRequiresFullScreen` left unset; the layout handles any window size | — |
| Status bar | `UIStatusBarStyleLightContent` + `AnnotatedRegion` at runtime | `tool/ios_setup.sh` |
| Export compliance | `ITSAppUsesNonExemptEncryption = false` | `tool/ios_setup.sh` |
| Launch screen | background `#1C1F24` | `ios/Runner/Base.lproj/LaunchScreen.storyboard` (documented exception: the storyboard can't read the Dart config) |
| App icon | Flutter placeholder | — |
| Fonts | system SF Pro (`typography.fontFamily = null`), offline | — |
| Plugins | `shared_preferences` (Design Panel edits, Recent Words) via CocoaPods | `ios/Podfile`: `platform :ios, '17.0'` (CocoaPods can't parse `$(RECOMMENDED_IPHONEOS_DEPLOYMENT_TARGET)`) and a `post_install` that raises pod targets to 17.0 (Xcode 27 rejects the plugin's 13.0) |

`tool/ios_setup.sh` is one-shot: it refuses to run on an already-patched
project. **To change the bundle id later** (e.g. when transferring to the
client's Apple account): Xcode → Runner target → General → Bundle Identifier
(also update the RunnerTests target), then commit `ios/`.

To bundle a custom font later: add it under `assets/fonts/`, declare it in
`pubspec.yaml`, and set `typography.fontFamily`.

## 4. Testing

`flutter test` runs:

- unit tests for the config (`test/core/design/`), count formatting, and both
  cubits;
- widget tests for the home canvas: a layout matrix (834×1194, 1194×834,
  507×694, each with the software keyboard off and on) and a behaviour file
  (config-driven content, accent consumers, semantics, search/Home, counter);
- `test/architecture/no_hardcoded_literals_test.dart`, which fails if a string,
  number (other than 0/1), hex value, `Color(`, `Colors.*` (except
  `Colors.transparent`), `Icons.*`, `Duration(`, `FontWeight.wNNN` or
  `TextStyle(` appears in `lib/features/**/presentation/` or `lib/app/app.dart`.
  A line may opt out with a trailing `// literal-ok: <reason>`.

Not tested in M1: golden images (the test font differs from SF Pro), very
narrow (320 px) windows, and text-scale stress (the clamp token stays).

## 5. Delivery: TestFlight and the accent comparison

- **Preferred:** add the client as an **internal tester** (an App Store Connect
  user on the developer's team). Internal builds need no Beta App Review.
- **Fallback:** an external test group with a public link. The first external
  build goes through Beta App Review (typically 24–48 h).
- Create the App Store Connect app record early; TestFlight timing gates the
  milestone's visual verification.

**Accent comparison (crimson vs purple)** – pick one:

1. Two builds: upload the default (`crimson`), then set
   `assets/config/design_overrides.json` to `{"accent":"purple"}`, bump the
   build number (`version: 0.1.0+N` in `pubspec.yaml`), upload, and revert the
   override afterwards.
2. Side-by-side screenshots from the simulator or device, taken with the same
   override.

There is no in-app accent switch.

## 6. Architecture in one paragraph

`DesignConfig` (immutable, `copyWith`, partial `fromJson`) is the single design
root; defaults live in `lib/core/design/design_defaults.dart`.
`DesignConfigLoader` applies `assets/config/design_overrides.json` on top of the
defaults at start-up (never crashes; falls back to defaults).
`DesignConfigCubit` holds the config; widgets read it with `context.design` /
`context.styles` in `build` and `context.designRead` in callbacks.
`MasterCanvas` is the page shell (Canopy + body + Ground Layer), so Home is
present on every page by construction. `SearchCubit` holds the query and the M1
"pending" status; `EntryCounterCubit` reads an `EntryCountRepository` (M1:
placeholder returning null; M2: the corpus count).

**Design Panel.** Long-press the title to open it
(`lib/features/design_panel/`). Every row is data in
`lib/core/design/design_panel_spec.dart` (label, override path, range). A change
calls `DesignConfigCubit.edit(path, value)`, which re-applies the panel's
partial override through `DesignConfig.fromJson`, so panel values pass the same
validating readers as the bundled override. `DesignEditsStore`
(`shared_preferences`) saves the edits; `bootstrap` loads them at start-up. A
test round-trips every panel row through its path, so a row pointing at the
wrong setting fails.

**Recent Words.** The history button beside Home
(`lib/features/recent_words/`) lists the last 10 searched words, newest first,
with no repeats (ignoring case); each drops off 24 hours after it was last used.
`SearchCubit(onSearch:)` records every non-blank submit and
`SearchCubit.search(word)` reruns one. `RecentWordsStore` (`shared_preferences`)
saves the trail; `bootstrap` loads it, and expired words are dropped on load and
whenever the dropdown opens.

## 7. Implementation notes

Choices made where the plan (rev. 2) was ambiguous or would not compile/run as
literally written:

1. **CenterStage tree order.** `LayoutBuilder` wraps the `SingleChildScrollView`
   (the plan's tree showed it inside, where its height would be unbounded and
   `minHeight: constraints.maxHeight` would be infinite).
2. **Width formulas live on `DesignConfig`.** `stageWidthFor`, `bubbleWidthFor`,
   `titleBoxWidthFor`, `centerStageBias(isLandscape:)` and
   `noticeReservedHeight` keep arithmetic literals (e.g. `2 ×`) out of widgets,
   so no `// literal-ok` exemptions are needed (current count: 0). The layout
   test recomputes the bubble width independently from the raw tokens.
3. **Search callbacks.** `onChanged`/`onSubmitted` are closures that call
   `context.read<SearchCubit>()` when they fire, rather than tear-offs evaluated
   during `build`.
4. **Home semantics.** The label sits on an inner
   `Semantics(label:, excludeSemantics: true)` inside the `TextButton`, so the
   button's own node (which carries the tap action) reads "Return home". An
   outer `Semantics(button: true, excludeSemantics: true)` would have dropped the
   tap action for VoiceOver.
5. **Title semantics** uses `container: true` so the title is its own node with
   the exact label "Lexomasticon" (D7).
6. **Home icon colour** is set explicitly to `colors.textSecondary`; the label
   inherits the theme's `TextButton` foreground (`textSecondary`). Canopy-link and
   Home-label text styles carry no colour on purpose.
7. **Notice reserve** uses `ConstrainedBox(minHeight:)` (not a fixed height) so a
   larger Dynamic Type size can still grow the notice.
8. **Layout test, keyboard on.** "Canopy above title" and the 25–45 % title band
   are asserted with the keyboard off only: with a tall keyboard in the compact
   window the centre stage legitimately scrolls the title under the canopy to
   keep the focused bubble visible. With the keyboard on, the test asserts Home,
   the Ground Layer and the bubble are above the keyboard, and the bubble is
   between the canopy and the Ground Layer.
9. **Text-field count** in the semantics test uses
   `find.semantics.byFlag(SemanticsFlag.isTextField)`.
10. **JSON readers.** `canopyLinks`: one malformed item makes the whole list fall
    back. `readInt` accepts integral doubles (`180.0`). `fontFamily` accepts an
    explicit JSON `null` (system font); `TypographyTokens.copyWith` cannot reset
    it to `null`.
11. **Counter semantics** has its own singular/plural formats
    (`entryCounterSemanticsFormatOne` / `entryCounterSemanticsFormat`) and a
    spoken placeholder, so VoiceOver never reads "1 entries" or a dash.
12. **`.gitignore`.** An interim Flutter ignore list is committed so nothing
    generated is committed before the Mac setup; step 2 replaces it with the
    scaffold's.
13. **API verification.** Code was written without an SDK but checked against
    the Flutter `stable` branch source (3.47.x at the time of writing) for
    every non-trivial API used: `TextButton.styleFrom(overlayColor:)`,
    `MediaQuery.withClampedTextScaling`, `TextField.onTapOutside`,
    `FakeViewPadding`, `find.semantics.byFlag`, `FontFeature` export, and no
    deprecated members (`withOpacity`, `.value`, `MaterialStateProperty`,
    `textScaleFactor`, `ColorScheme.background`).
