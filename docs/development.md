# Lexomasticon: Development Guide

Developer-only notes for building, testing and shipping the iPad app. The
client-facing settings map is `docs/SETTINGS_GUIDE.md`. The client's
plain-English handover guide is `docs/HANDOVER.md`; keep its paths and build
steps true when files move or the toolchain changes.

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

Two pubspec settings keep a newer local Flutter (e.g. 3.47) on that baseline:
`dependency_overrides` holds `url_launcher_android` at 6.3.30 (6.3.31+ needs
Flutter 3.44; Android isn't shipped), and `flutter: config:
enable-swift-package-manager: false` keeps the plugins on CocoaPods, so a build
doesn't migrate the Xcode project to Swift Package Manager.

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

# 8. TestFlight (see section 6)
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
| Files app access | `UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace` = true: Files shows On My iPad › Lexomasticon › imported (one `<id>.md` per added word) so the client can upload them to GitHub; edits/deletes there apply on next launch | `ios/Runner/Info.plist` |
| Poetry Corner model | Apple Foundation Models (on-device, offline, free) via `ios/Runner/PoetryChannel.swift`, registered in `AppDelegate.didInitializeImplicitFlutterEngine`. Behind `#if canImport(FoundationModels)` + `#available(iOS 26.0, *)`; the framework is weak-linked automatically (check: `otool -l build/ios/iphoneos/Runner.app/Runner` shows `LC_LOAD_WEAK_DYLIB` for FoundationModels), so the app still starts on iOS 17. Needs iPadOS 26 + Apple Intelligence (M1 or later, turned on); otherwise the page shows a "not available" note. Poems and inputs never leave the iPad and are not stored, so the privacy manifest is unchanged | `ios/Runner/PoetryChannel.swift`, `lib/features/poetry/data/apple_poem_writer.dart` |
| Privacy manifest | `NSPrivacyTracking = false`; UserDefaults reason `CA92.1` (Design Panel edits and Recent Words saved on the device via `shared_preferences`); collected data: Search History, not linked to the user, not tracking, App Functionality (See Images sends the word to Brave, which keeps query logs up to 90 days). Plugins ship their own manifests. Check: Organizer › archive › Generate Privacy Report. Keep the App Store privacy label and privacy policy in line with it | `ios/Runner/PrivacyInfo.xcprivacy` (Runner target, Copy Bundle Resources) |
| Launch screen | background `#1C1F24` | `ios/Runner/Base.lproj/LaunchScreen.storyboard` (documented exception: the storyboard can't read the Dart config) |
| App icon | Flutter placeholder | — |
| Fonts | system SF Pro (`typography.fontFamily = null`), offline | — |
| Plugins | `shared_preferences` (Design Panel edits, Recent Words), `file_picker` (Add words; Files picker, no permission string needed) `path_provider` (added words in Documents) `url_launcher` (See Images' source-page link, opens Safari; https only) and `webview_flutter` (Extras pages, bundled HTML in WKWebView, offline) via CocoaPods | `ios/Podfile`: `platform :ios, '17.0'` (CocoaPods can't parse `$(RECOMMENDED_IPHONEOS_DEPLOYMENT_TARGET)`) and a `post_install` that raises pod targets to 17.0 (Xcode 27 rejects the plugin's 13.0) |

`tool/ios_setup.sh` is one-shot: it refuses to run on an already-patched
project. **To change the bundle id later** (e.g. when transferring to the
client's Apple account): Xcode → Runner target → General → Bundle Identifier
(also update the RunnerTests target), then commit `ios/`.

To bundle a custom font later: add it under `assets/fonts/`, declare it in
`pubspec.yaml`, and set `typography.fontFamily`.

## 4. The word library (corpus)

The client's entry files live at the repo root and are never edited. Every iOS
build bundles a fresh copy of them automatically: the Runner target's
**Sync Corpus** build phase (before Flutter's own Run Script) runs
`tool/sync_corpus.dart`, so `flutter run`, `flutter build ios`,
`flutter build ipa` and Xcode archives always contain the client's current
files, with no manual step. You can still run it by hand:

```bash
dart run tool/sync_corpus.dart     # same as the build phase; run it before `flutter test` after new entries arrive
dart run tool/corpus_report.dart   # what the engine reads from each entry, and link targets with no entry yet
```

`sync_corpus` copies every root file whose front matter has a `type:` key, or
that has no front matter and a `**Definitions**` / `**Etymology**` line or a
`### definitions` / `### etymology` heading (the client's "Dense Obsidian"
layouts, pasted straight from Obsidian), to
`assets/corpus/<slug>.md` (slug = the file name lowercased, spaces turned into
`-`, extension removed) and deletes stale copies. It accepts the client's
common slips: a misspelt extension (`,md`, `.MD`, `.markdown`, none; these are
included and listed so they can be renamed), and a short note pasted above the
front matter (`The Pristine Code Structure: infinity.md`). `README.md`,
`TEMPLATE.md`, `CLAUDE.md`, `PROJECT_CONTEXT.md`, `test-file-*.md` and
`text-file-*.md` are never included. `assets/corpus/` is committed, and
`test/corpus/corpus_sync_test.dart` fails when it is out of date. If
`flutter test` still sees the old file count after a sync, delete
`build/unit_test_assets` (Flutter caches folder assets there).

A build only contains the files that existed when it was made. Milestone 5
(runtime import from the iPad) adds files on the device without a new build.

`yaml` and `markdown` (both pure Dart, no pods) are used by the parser in
`lib/core/markdown/`.

The parser also reads the Dense Obsidian layout
(`test/fixtures/corpus/dense-obsidian.md`): a paragraph opening with a bold
label from `inlineSectionLabels` (`**Etymology** From Greek…`), a
`<details><summary>` dropdown and a `> [!info]- Title` callout each start a
section. In The Works, Morse code written as a line of letters over a line of
codes shows as a grid with each code under its letter, and plain `a • b • c`
synonyms, antonyms and rhyming words open like links. A `Seed Continuum`
section of `* 13. ultimatum (baseline anchor: …)` lines shows as a 1–15
ladder (`test/fixtures/corpus/seed-continuum.md`): missing ranks stay out, the
entry's own word or the `baseline anchor` is the highlighted seed.
The client's tiered layout (`test/fixtures/corpus/tiered-continuum.md`) works
too: a `## I. The Continuum Matrix` heading (a leading roman numeral is
ignored), rungs as `**1. peckish**` under `###` tier headings that show as
group labels, the line under a rung as its note, `[UNPOPULATED]` rungs left
out. A `word:` front-matter key names the entry when the `#` heading is a
page title (`# THE HUNGRY CONTINUUM`).
The Epicheirema template (`test/fixtures/corpus/epicheirema-continuum.md`,
the client's `hungry.md`) puts the same ladder after the dictionary sections
under `## III. THE HUNGRY CONTINUUM (1 – 15 MATRIX)`. With a `## word` title its
`###` tiers would parse as sections of their own, so the parser folds the
sections holding rungs back under that heading: one ladder, tier labels kept.
The Works doesn't show any of these 1–15 sections (client's call, 12 Nov
2026: the Lexomasticon continuum line covers it). The parser still reads them
(`continuumSteps` in `section_reading.dart`), so bringing the ladder back is a
change in `WorksView` only.

With no `#` title, a first `## word` heading is the title and its `###`
headings are the sections when it matches the file name or the front-matter
`word`/`word_core`, or when it is the file's only `##` heading above `###`
sections (so `## aspersions` in `aspersion.md` still works). A heading that
differs from `word_core` only by an apostrophe keeps its own spelling
(`## ARFARFAN'ARF` with `word_core: arfarfanarf`)
(`test/fixtures/corpus/headed-obsidian.md`). Morse letters and codes may sit
on adjacent lines, and translations written as `Mandarin • 论证结构` lines show
as one row per language. Translations always show one line per language,
the words lined up after the longest language name.
A plain first line that is the file's own word (`pulchritude`, typed on GitHub
without `##`) counts as that title when `###` sections follow.

### Word funnel (M6)

The client adds words without hand-checking each file. Everything runs in his
GitHub repo through `.github/workflows/funnel.yml`; there is no server and no
AI account.

| Step | What happens | Code |
|---|---|---|
| Upload | `.md` files (one word or many) go into `funnel/inbox/`, from Safari (Add file › Upload files) or Working Copy | |
| Process | Bulk files are split into one entry each, then each entry loses anything after its versioning block (`trimAfterVersioning`, also used by Add words). Each entry gets `funnel/review/<id>/` with `entry.md` (what joins the library), `source.md` (the piece as split from the upload; Copilot boxes already unboxed) and `meta.json` (problems). `<id>` is `r` + 32 random hex. Inbox files are removed only after their review copies are written | `FunnelRunner`, `checkBatch` |
| Review list | One "Funnel review" issue (split by size under 60,000 bytes): a count line (library words, waiting, added through the funnel from `funnel/added.md`), then the words under three headings: "Already in the library", "Waiting twice", "New words". Each word is `- [ ] r<id> · <title>`; blocked words have no box and say "needs fixing". Full problems: `funnel/review/SUMMARY.md` | `review_list.dart` |
| Approve | The owner ticks a box. Ticks count only when the owner alone has edited the issue since the bot last wrote it (GraphQL `userContentEdits`), from the owner's own event or a later run; otherwise they are dropped and the owner re-ticks; only exact canonical lines with one known id count; the move re-checks every blocking rule, never overwrites a root file and keeps `entry.md` byte for byte | `FunnelRunner._approve` |
| Copilot boxes | A file of words each in its own code box with a bare title line above a `noun · …` line (Copilot copied as text, client 9 Dec) is unboxed first: fences go, titles become `## word`, plain section names `### …`, the part of speech is italicised and continuum stops become one bullet each | `unboxCopilot` |
| No-tick add | With `Add new words without a tick: yes` in `funnel/settings.md` (client 9 Dec; on in the repo, off when missing), every waiting word that nothing blocks, that isn't a copy of a library word and has no words cut after it is approved in the same run; the rest wait | `FunnelRunner._autoAdd`, `autoAddFromSettings` |
| Run report | After a run that added, dropped or discarded words, the workflow comments on the bot's review issue it just wrote, edited or closed, or opens a "Funnel report" issue when there is none (`@owner`, so GitHub emails him): added, discarded, repeats dropped, and what still waits | `runReport`, plan `comment` |
| Double saves | Of one word twice in one file only the later copy is kept (two files in one run both stay: file names don't say which was saved last); an exact copy of a waiting or library word is dropped, unless text was cut after its versioning; a changed copy of a waiting word from a later run replaces it (old folder and line go). Reported as `dropped` | `FunnelRunner._newest` |
| Discard | A library duplicate's line has a second line `- [ ] discard r<id> · <title>`; ticking it (same owner rule as approve) deletes that upload's folder, library untouched. Read before approvals, so ticked both ways = discarded. Only for words whose recorded problems show the duplicate, blocked ones too | `discardedIds`, `FunnelRunner.run` |
| Reject | Delete the word's `funnel/review/<id>/` folder; the next run drops it from the list | reconcile |
| Fix | Edit `funnel/review/<id>/entry.md`; every run re-checks each waiting word and redraws its line | `FunnelRunner._recheck` |
| Next words | `funnel/next-words.md`: synonyms, antonyms, continuum and related words with no entry yet, capped by `Next list limit:` in `funnel/settings.md` (default 50) | `next_words.dart` |

Blocking (can't be ticked): not a word entry, front matter without `type:` or a
denied name (the build would skip it, `isCorpusFileName`/`isCorpusSource`, the
same rules as `tool/sync_corpus.dart`), a word type without definitions, a
title that isn't a safe file name. Warnings: a word already in the library
(its line says so; ticking writes the new text into that one library file,
keeping its name so links still work; refused when more than one file is that
word, or when the line didn't say so yet; its discard line throws the upload
away instead),
missing template sections (`kEpicheiremaRequired`, v1.4), seed not at (7) on
its continuum line (`continuumLine`, one-line or one bullet per stop), links
to words with no entry, American spelling (`british_spelling.dart`; Australian
exceptions are a marked empty set until the client confirms), capitals in the
lexical family links or continuum that aren't names (`capitalsNotNames`; names =
`is_proper_noun: true` entries plus `Names:` in `funnel/settings.md`), already
on review, twice in one upload.

The workflow runs on pushes to `main` under `funnel/`, on edits to the
funnel's own issues by the repo owner, and by hand (Actions › funnel › Run
workflow, e.g. after a failed issue update). Actions are pinned by commit SHA, one
run at a time (`concurrency: funnel`), each from a fresh `main`; if `main`
moved meanwhile, the run resets to it and runs the funnel again before
pushing (up to 3 tries). Commits made with the workflow token don't trigger it
again. Links in `funnel/` are never followed; checkout stores no credentials
and only the `git push`/`fetch` get the token, never the funnel itself. From a checkout:

```bash
dart run tool/funnel.dart run --dry-run   # what the next run would do
dart run tool/funnel.dart scan            # writes funnel/library-scan.md (US spellings, capitals); removed 1 Dec once clean, run again if needed
dart run tool/funnel.dart prompt          # funnel/COPILOT-PROMPT.md from funnel/prompt-example.md
```

### Poetry Corner (M7)

Opens from the Home button or by typing "Poetry Corner" / "Poetry partner"
(`lib/features/search/launch_page.dart`; `SearchStatus.launch`, never "not
found", never Recent History). The page uses `MasterCanvas(nav:
CanopyNav.exitOnly)`: one crimson X, no `<` `>`, so the word trail can't move.

- Domain (pure Dart, `lib/features/poetry/domain/`): `PoemRequest`/`PoemStyle`
  (stanza sizes), `PoemSeed.bounded()` (caps imported titles/links before they
  reach a prompt or the crimson matcher), prompt builders, `normalizePoem`,
  `shapeProblem` (exact line/stanza counts, hard gate), `prosodyProblem`
  (spelling-based syllables/rhyme, best-effort repair only), `appraiseShape`
  (left box), `normalizeNote` (2–3 sentences), `seedWordRanges` (crimson).
- `PoetryCubit`: one native request at a time (`busy` + owner id, cleared in
  `finally`), `_writeToken` for poem/note work (bumped by edits and close) and
  a separate `_availabilityToken` (resume / Check again never drops a poem).
  Up to 2 repair retries; a "too long" reply switches to a minimal prompt for
  the rest of the attempt. The page draws only from the `PoemResult` snapshot.
- `PoemWriter` is provided by `LexomasticonApp(poemWriter:)`: the Apple
  writer in `bootstrap`, `NoPoemWriter` (unsupported) by default and in tests.
- On-device check (REVIEW.md simulator flow, walkthrough kept out of the
  repo): open Poetry Corner, theme "the tide", Haiku, Write. When this Mac's
  simulator has Apple Intelligence a real haiku and both boxes appear;
  otherwise the "not available" note shows.
- Seed (CR50, 8 Dec): any typed word is the seed (`seedFromTyped`); a library
  word, typed in full or picked from the list, brings its related words.
- Everyday seed words (CR54, 9 Dec): the drop-down lists library titles first,
  then `assets/words/everyday.txt` (`seedSuggestions`). That list (~31,600
  words, ESDB size 50, Australian spelling, lower-case headwords only) is
  built by `dart run tool/everyday_words.dart <scowl-pre.txt>` (no words ESDB marks offensive or vulgar, plus `excludedWords`) from the
  English Speller Database (github.com/en-wl/wordlist, branch v2,
  `data/scowl-pre.txt`; the source stays out of the repo). Its licence needs
  the notice: `assets/words/ESDB-COPYRIGHT.txt` ships with the app and
  `copy.poetry.wordsCredit` shows at the foot of the form. `bootstrap` loads the list once (`loadEverydayWords`, none on error) and `LexomasticonApp(everydayWords:)` provides it.

### Search as you type (M8)

`SearchCubit.changed` fills `closestWords` and `meaningMatches` from
`CorpusIndex.words` (`WordSearch`, `lib/features/corpus/domain/word_search.dart`,
built with the index off the main thread; `closestWords` is its whole A to Z
list, `closest` the row it opens at) once `layout.predictiveFrom` letters
are in; `SearchPredictions` draws them. Later typing always wins over a slow
library. While the list is open the centre block sits at the top and, on a
page shorter than `layout.predictiveTitleMinHeight`, the title leaves; the
bubble is keyed so it keeps its text and focus. The list is a
`TextFieldTapRegion`, so touching it doesn't close the keyboard. On Search
with no such title, `sameLetters` finds it without its accents, then a single
`nearMisses` match opens if `isSureSlip` (one letter off, six letters or more,
the same first letter); everyday words, their plurals and verb forms (`containsForm`) and American spellings are never swapped (American spellings
look up the British title).

### Colour Search (M8)

`lib/features/colour/`, from `docs/colour-matrix-&-dynamic-swatch-narrowing.md`.
`parseColour` reads a name (`colour_names.dart`), hexcode or RGB code;
`SwatchRow.first` / `.narrow` make rows 1 and 2, `.fine` the last one
(4 swatches, `kFineGap` apart, so they can pass their neighbours); `ColourCubit` holds the rows and
picks. At level 2 there can be fewer than 12 whole RGB values between
two neighbours, so those rows step one channel at a time. Only when the gap holds
fewer colours than needed does that row run past its fence, by what it is short.
The result swatches use the opposite hue (`Rgb.reverse`, `darkHue`, `lightHue`)
with the closest name (`Rgb.name`, from `colour_names.dart` and the 1,564 in
`ntc_colour_names.dart`, CC BY 2.5: keep the credit line `copy.colour.credit`) and
`copy.colour.sample` as text, in whichever of them reads best.

### Extras (his offline pages)

Every `.html` page at the repo root (e.g. `tennis-grand-slams-2000-2026.html`)
is copied by `tool/sync_corpus.dart` to `assets/extras/` (spaces become
dashes; `test/corpus/corpus_sync_test.dart` fails when it's stale). The Home
"Extras" button opens `ExtrasPage`: one card per page in his portal look
(IMG_2249: coloured left edge, title, one-line description). His root
`index.html` is the menu: `portalCards` reads its `<a href>` cards
(`card-title`, `card-desc`, `border-left-color`, else the `.portal-card`
rule's edge, else `colors.accentCrimson`) and sets each page's title, line,
colour and order; pages not on it follow by their own `<title>`.
`loadExtraPages` (asset manifest) never lists `index.html` itself or a file
that isn't a whole page (`isExtraPage`: no `<!doctype html`/`<html`, e.g. a
pasted code piece). A page opens in
`ExtraViewPage` through `ExtraViewer`, provided by
`LexomasticonApp(extraViewer:)`: the app uses `webExtraViewer` (the
`webview_flutter` package, the iPad's WKWebView; the page's HTML gets a
no-network Content-Security-Policy from `offlineHtml` (inline styles/scripts,
`data:` images only), plus `extraTapOutside` so a tap outside a cell closes
its pop-up on the iPad and every navigation off the page is refused, so
Extras stay offline whatever a page links to); tests pass a fake. The
`webview_flutter_*` platform packages are pinned in `dependency_overrides`
so the lock keeps Flutter 3.41.6. Side pages share `SideRoute` and the crimson X (`UiKeys.sideExit`,
`copy.exitSemanticsLabel`).

## 5. Testing

`flutter test` runs:

- unit tests for the config (`test/core/design/`), count formatting, and both
  cubits;
- widget tests for the home canvas and the entry page: a layout matrix
  (834×1194, 1194×834, 507×694, each with the software keyboard off and on, for
  home and for the long `deception` entry) and behaviour files (config-driven
  content, accent consumers, semantics, search, not-found and suggestions,
  Home, Recent Words navigation, Case Flattening, counter);
- unit tests for the parser (against copies of real entries in
  `test/fixtures/corpus/` plus synthetic edge cases), the index, the corpus
  loading and the sync guard;
- `test/architecture/no_hardcoded_literals_test.dart`, which fails if a string,
  number (other than 0/1), hex value, `Color(`, `Colors.*` (except
  `Colors.transparent`), `Icons.*`, `Duration(`, `FontWeight.wNNN` or
  `TextStyle(` appears in `lib/features/**/presentation/` or `lib/app/app.dart`.
  A line may opt out with a trailing `// literal-ok: <reason>`.
- Search as you type (`test/features/corpus/word_search_test.dart`,
  `test/features/search/`) and Colour Search (`test/features/colour/`): the
  lookups and colour maths, plus both screens in all three sizes with the
  keyboard off and on.
- Poetry Corner (`test/features/poetry/`): domain rules per style, the cubit
  with a scripted fake writer (malformed replies, retries, exit/edit/resume
  during a write), the page (limits, greying, crimson, both boxes, loading
  library) and the Dart side of the native channel.

Not tested in M1: golden images (the test font differs from SF Pro), very
narrow (320 px) windows, and text-scale stress (the clamp token stays).

## 6. Delivery: TestFlight and the accent comparison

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

## 7. Architecture in one paragraph

`DesignConfig` (immutable, `copyWith`, partial `fromJson`) is the single design
root; defaults live in `lib/core/design/design_defaults.dart`.
`DesignConfigLoader` applies `assets/config/design_overrides.json` on top of the
defaults at start-up (never crashes; falls back to defaults).
`DesignConfigCubit` holds the config; widgets read it with `context.design` /
`context.styles` in `build` and `context.designRead` in callbacks.
`MasterCanvas` is the page shell (Canopy + body + Ground Layer), so Home is
present on every page by construction. `EntryCounterCubit` reads an
`EntryCountRepository`; `bootstrap` passes `CorpusEntryCountRepository`, which
waits for the library and returns its number of distinct entries.

**Corpus and search.** `parseEntry` (`lib/core/markdown/`, pure Dart, never
throws) turns a file into an `Entry` (`lib/features/corpus/domain/`): the
title, type, tags, `is_proper_noun`, part of speech, the Surface definition
and Related Entries (taken from the sections named in `section_aliases.dart`),
every section in order for The Works, and warnings. `CorpusIndex` finds an
entry by title or id after `normalizeKey` (`lookup`, used by links) and
suggests prefix matches; typed searches use `find`, which also forgives edge
punctuation (`deception.`) and a plural `s`/`es` (`aspersions`). The "No
entry" line is one ellipsised line, so a pasted wall of text can't fill the
page.
`AssetCorpusRepository` lists `assets/corpus/` from the asset manifest and
parses in `Isolate.run`; `CorpusCubit` (created in `bootstrap`, loaded right
after `runApp`) exposes `ready`. `SearchCubit.submit` waits for it and emits
`found(entry)` or `notFound(suggestions)`; only found entries reach
`onSearch` (Recent Words, by title). `HomePage` listens for `found` and calls
`TrailCubit.visit`; from home it also pushes the one `EntryRoute` →
`EntryPage` (inside `MasterCanvas`), and from an entry page (Recent History)
the open page shows the new word. Home, X and the iOS edge swipe pop to the
first route and keep the trail.

**Trail and links (M3).** `TrailCubit` (`lib/features/trail/`) holds the stops
since Home, each `(entry, works)`, and the index on screen. `EntryPage` renders
`trail.current`, keyed by `(id, works)` so every change starts at the top; the
toggle calls `toggleWorks()` (no new step). The Canopy's `EntryNavBar` is the
`< X >` bar; on Home (`onHome`) `<` pushes `EntryRoute` back onto the trail's
current word, `>` is greyed out and X is hidden. An invisible key-less twin
(`ghost`) on the left keeps the Canopy's links centred and clear of it. `open_entry.dart`: `watchLinkTarget` resolves a `LinkRef` through
`CorpusIndex.lookup`; `openLinked` records Recent History and visits in The
Works (`isSurfaceOnly` → Surface); `showLinkUnavailable` shows the transient
notice for links with no file.

**Blocks and The Works (M3).** `parseEntry` fills `Section.blocks` with
`MarkdownBlocks.parse` (paragraphs and list items of plain / bold / italic /
link runs; `[image_…]` paste artifacts stripped, as in `MarkdownText.toPlain`),
in the isolate. `section_reading.dart` (pure) gives `roleOf`, `displayHeading`,
`labelledRows`, `linkRow`, `levelOf` and `continuumTokens`. `WorksView` renders
by role: Definitions Matrix / Usage / Translations as labelled rows, level
sections grouped into one matrix, link-only lists as `LinkWord` rows, Morse and
Translations in a folded accordion, the trail as words and arrows with the
active seed in crimson. `LinkedText` owns and disposes its
`TapGestureRecognizer`s. `EditorialFlag` is the Drought Flag for an empty
definition, level or section.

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
(`lib/features/recent_words/`) lists the last `layout.recentWordsMax` (10) words found by search or
opened from a link, newest first,
with no repeats (ignoring case); each drops off a week after it was last used.
`SearchCubit(onSearch:)` records each found entry's title and
`SearchCubit.search(word)` reruns one. `RecentWordsStore` (`shared_preferences`)
saves the trail; `bootstrap` loads it, and expired words are dropped on load and
whenever the dropdown opens.

**Add words and See Images (Milestone 5).** Long-press the title → Design
Panel → "Words". *Add words from Files…* opens the iOS Files picker
(several files at once). Each file is checked by `planImport`
(`lib/features/corpus/domain/corpus_import.dart`): not a `.md`, unreadable, or
neither front matter nor a definition → listed as not read; otherwise added,
updated (same id as a bundled or earlier word: the new file wins) or already up
to date. One file holding many entries is split by `splitBulkFile`: at the
file's title-level heading (`## deception`) when every piece has its own
definitions or etymology, or at each `---`/`type:` front-matter block. Good
entries are saved as `Documents/imported/<id>.md` (`ImportedCorpusStore`), the
library reloads, and a report lists every file. They stay on that iPad only;
other users get new words through the bundled corpus in an app update.

*See Images* sits on every Standard page. It sends the word to the Brave Search
image API and shows `layout.imageCount` Brave-hosted thumbnails in one row,
each with its page title (`layout.imageTitleMaxLines` lines) and site name
under it. Tapping a picture opens it larger with the full title, the site and
an Open source page button (Safari, https links only). Brave gives no
description of why a picture matches the word; the page title is the tie-in.
Nothing is saved; no key, no connection and no results each show a short
message.

The key is built into the app, so every iPad gets pictures with no setup, and
it is never committed. Put it in a git-ignored `.env` at the repo root:
`BRAVE_KEY=…`. The Runner target's **Sync Corpus** build phase copies that one
line into `assets/env/brave_key` (also git-ignored) on every Xcode build
(simulator, `flutter run`, Archive), and `bootstrap` reads it with
`loadBuiltInImageKey`. No `.env` means no key and the "Images aren't
available…" message, so check `.env` exists on the machine that archives. There
is no key field in the app. The key ships
inside the app, so keep Brave's monthly spending limit set, and swap the key in
`.env` if it is ever misused.

Simulator check: `flutter test integration_test -d "iPad Pro 11-inch (M5)"`.
With `.env` present the live checks run (5 real pictures, also through the
whole app); without it they skip and the app test expects the "not available"
notice.

## 8. Implementation notes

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
