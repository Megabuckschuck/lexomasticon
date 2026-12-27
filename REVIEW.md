# REVIEW.md

How to review Lexomasticon properly: what counts as a real failure, how serious
each kind is, what to ignore, how to drive the app, and how to report. Read it
before reviewing a branch, a PR or a build. `CLAUDE.md` has the architecture,
`docs/development.md` the full developer guide, `.client/scope.md` (git-ignored)
the agreed scope.

## 1. What the app is (so you judge the right thing)

- iPad-only (iOS 17+), offline Flutter app. The client is Gerard. He checks every
  build on his **iPad Pro 11-inch (M5)** through TestFlight and pays a milestone
  only after that check. A failure on that device is the failure that matters.
- The content is Gerard's Markdown entry files at the repo root. The app copies
  them into `assets/corpus/` at build time, parses them, and shows each word as
  **The Surface** (Standard page) and **With The Works**.
- What he cares about most: parsing quality (his files show correctly), a clean
  search-first look (dark slate, off-white text, muted crimson accent),
  linked navigation that never dead-ends, and everything adjustable in the
  Design Panel (long-press the title).
- **There is no browser build.** The app has no web target (`web/` must never
  be committed), so there's nothing to open in a browser. Use the iPad
  simulator (§4) to drive the app's features. Browser tools are only for
  App Store Connect / TestFlight pages. Use the developer's existing Chrome
  profile there, and never sign in for him.

## 2. What counts as a real failure

A finding is real only when you can name the input, the steps and the wrong
result. Each of these is a real failure:

**App and data**
- The app crashes, hangs on launch, or shows a red/grey Flutter error screen.
- A root entry file that is typed (`type:` front matter, or a
  `**Definitions**` / `### etymology` layout) is missing from search or from
  `assets/corpus/`, or the corpus count in the Ground Layer is wrong.
- A word is searchable but its page shows the wrong title, a missing section
  that *is* in the file, raw Markdown (`**`, `###`, `[[…]]`, `[image_….png]`),
  or text from another entry.
- The parser throws. `parseEntry` must never throw; bad input gives
  warnings and the Drought/Editorial Flag.
- Words added on the iPad (Add words, M5) are lost after a restart, or a good
  file is rejected, or a bad one is accepted silently. The per-file report must
  list every picked file.

**Navigation**
- A link that should open a word (Related Entries, synonyms, Continuum Trail)
  does nothing, opens the wrong word, or crashes.
- `< X >` is wrong: back/forward don't follow the trail, forward isn't greyed
  out at the newest page, or X doesn't return Home.
- Recent History is wrong: it repeats a word (ignoring case), shows more
  words than the Design Panel's "Recent History: number of words" (default
  10), keeps words older than a week, or isn't newest first.

**Layout and design**
- Something overlaps, clips or goes off screen in portrait 834×1194, landscape
  1194×834 or the compact window, with the keyboard off or on.
- A Design Panel row doesn't change what it says it changes, or an edit is
  lost after a restart.
- A literal (string, number other than 0/1, colour, duration, icon, text
  style) in `lib/features/**/presentation/` or `lib/app/app.dart`. The
  architecture test should catch these; a new `// literal-ok` counts as a
  finding (the count must stay 0).

**See Images (M5)**
- With the key present, See Images shows no pictures, more or fewer than
  `layout.imageCount`, or the "not available" notice.
- With no key, it crashes instead of showing the notice.

**Secrets and repo hygiene**
- The Brave key appears anywhere in git: a diff, a test, a doc, a log
  committed by mistake.
- Any of `.env`, `assets/env/brave_key`, `.client/`, `CLAUDE.md`,
  `android/`, `web/`, `macos/`, `linux/`, `windows/` is staged or committed.
- A change edits the client's files (`README.md`, `test-file-*.md`,
  `text-file-22.md`, root entry `.md` files, `docs/ethical-architecture.md`),
  the bundle id, the signing team or `assets/config/design_overrides.json`
  (must stay `{}`).

**Process**
- `dart format lib test` changes files, `flutter analyze` reports anything, or
  `flutter test` fails.
- `assets/corpus/` is stale against the root files (`corpus_sync_test` fails).
- A build is about to go to Gerard without the latest root files in it.
- Work beyond the signed milestone is built without the developer's OK, or
  work from a phase still being negotiated is built (see §5).

## 3. How serious each kind is

| Level | Meaning | Examples |
|-------|---------|----------|
| **P0 Blocker** | Can't ship. Gerard would reject the build, or harm is done. | Crash or launch failure; Brave key or `.env` in git; imported words lost; a build missing his newest files; client files or signing edited |
| **P1 Major** | A milestone feature is broken on the iPad M5. | Works view drops a section that's in the file; dead or wrong link; `< X >` / Recent History wrong; See Images empty with the key; valid import rejected; layout broken in a tested size or with the keyboard |
| **P2 Minor** | Works, but off-spec or fragile. | Colour/size not from a token; Design Panel row missing for a value that should be adjustable; wrong VoiceOver label; new `literal-ok`; missing test for new logic; doc out of sync (`docs/development.md`, `docs/SETTINGS_GUIDE.md`, `CLAUDE.md`) |
| **P3 Nit** | Taste or tidiness. | Naming, comment wording, a simpler way to write the same thing |

Rules for picking a level:
- On Gerard's device and visible to him → at least P1.
- Anything that exposes the key or touches money/signing → P0.
- Unsure between two levels → pick the higher one and say why.

## 4. How to drive the app (simulator)

Xcode 27 has **no Simulator.app**. Simulators run headless, so you drive the app
with integration tests and take screenshots with `simctl`.

```bash
# Find and boot Gerard's model (the UDID differs per machine)
xcrun simctl list devices | grep "iPad Pro 11-inch (M5)"
xcrun simctl boot <UDID>

# Unit + widget tests (always first)
dart run tool/sync_corpus.dart          # after new root files arrive
dart format lib test && flutter analyze && flutter test

# Real app on the simulator: real store, real network, whole app
flutter test integration_test -d "iPad Pro 11-inch (M5)"
flutter test integration_test/m5_app_test.dart -d "iPad Pro 11-inch (M5)"

# Build check without signing
flutter build ios --release --no-codesign
```

**Screenshots and video of a running test.**
1. Have the test print a marker with `debugPrint('…_SCREENSHOT_NOW')`. Then
   keep the app alive for a few seconds (`Future.delayed`).
2. Run the test in the background and watch its log for the marker.
3. When the marker appears, run `xcrun simctl io <UDID> screenshot <path>.png`.
   Run `xcrun simctl io <UDID> recordVideo <path>.mp4` for a walkthrough.
4. Look at the image yourself before reporting what it shows.

Save screenshots and throwaway walkthrough tests in the session scratchpad,
not in the repo. `integration_test/` holds only the committed `m5_test.dart`
and `m5_app_test.dart`.

**Feature walkthrough checklist** (what to exercise for a full review):
1. Launch: title, search bubble, Home, Recent History button, entry count.
2. Search a word that exists (`deception`, `acumen`): Surface opens; View With
   The Works / Return to The Surface toggle at top and bottom.
3. Search a word that doesn't exist: not-found message and suggestions.
4. Tap links in The Works (Related Entries, synonyms, a Continuum Trail word): the
   trail grows; `<` and `>` walk it; X goes Home; forward greys out at the end.
5. Recent History: order, no repeats, max 10.
6. Long-press the title: Design Panel opens; change a colour and a size, check
   the page updates and the edit survives a restart.
7. Rotate (portrait/landscape) and with the software keyboard on.
8. See Images on a Standard page: 5 pictures by default, Hide Images closes,
   the imageCount slider changes the count.
9. Add words (Design Panel → Words): good file added, non-Markdown rejected,
   bulk file split; report lists every file; count goes up; new word opens.
   Remove any test words you imported from the simulator afterwards.
10. `hungry` in The Works: no 1–15 continuum section (section III is left
    out for every word); the Lexomasticon continuum line stays, seed in crimson.

The simulator can't check the native Files picker UI, real-device offline
behaviour, or how things look on Gerard's physical screen. Report these as
**not verified**; never as passed.

## 5. What to ignore (not failures)

- **Client content problems.** A file written in the wrong layout shows
  oddly, and that's the file, not the app. Example: hungry-continuum-seed.md
  is a seed file with no definitions, so its Surface shows the intro
  paragraph. Flag it as a content note for Gerard, not as a bug. Typos,
  `,md` names and odd headings in his files are his to fix. The app should
  tolerate them, not "correct" them.
- **Words that are really in his file.** E.g. "empty" at rung 2 of hungry is
  his word, not a blank slot.
- **Brave image relevance.** Brave decides which pictures come back (zephyr
  returned trains). Only a broken request or display is a failure.
- **Font metrics.** Tests use a different font from SF Pro, so don't flag
  glyph sizes or demand golden images. Layout tests use measured rects.
- **Title spacing.** The title uses real letter spacing. Engine spacing
  that looks "uneven" is expected; don't add compensating padding.
- **The key ships inside the app.** That was the developer's decision
  (option 1, 2 Nov), limited by Brave's spending limit. A server proxy belongs
  to the large-library quote. Don't re-flag it; only flag the key appearing in
  *git*.
- **Features that aren't built yet.** Anything in `.client/scope.md` under
  change requests or quotes isn't missing; it's unpaid. Examples: extras A/B/C,
  CR11–CR26, the auto-placing continuum engine, the Elementary view, Trivia,
  Colour Search, word of the day, online updates, the large library or cloud
  pipeline, a separate See Images page, the Home image. Flag the opposite:
  any of these built without the developer's OK.
- **Imported words are this iPad only.** They don't sync to other users. That
  is by design in M5.
- `ios/` changes from Xcode upgrades that don't touch signing, bundle id or the
  Sync Corpus build phase.

## 6. How to report

Lead with one line: the verdict and the count by level, e.g. **"Not ready: 1
P0, 2 P1, 3 P2"** or **"Ready: 0 P0/P1, 2 P2"**. Then one block per finding,
most severe first:

```
[P1] Works view drops the "### synonyms" section
File: lib/core/markdown/section_aliases.dart:66
Steps: search "deception" → View With The Works
Expected: a Synonyms section with its words as links
Actual: section missing; the file has it at deception.md:<line>
Evidence: test 'works keeps every heading' (new, fails) / screenshot <abs path>
Status: verified on iPad Pro 11-inch (M5) simulator | verified by test | not verified (why)
Fix: one line, if obvious
```

- Use `file:line`, the exact word you searched, and the command or test you
  ran. Give screenshot paths as full absolute paths.
- "Verified" means you ran it in this session. Say plainly what you didn't
  run. Never report seeded or mock data as a working feature.
- One finding per root cause. If one bug breaks five screens, it's one
  finding with five symptoms.
- When the review instructions provide a findings tool (`ReportFindings`), use
  it in the same order instead of printing the list.
- Finish with the next step the developer can take ("fix P0/P1, then commit
  + push + PR?"). Don't commit, merge, archive or upload yourself.

## 7. Testing conventions

- **Where tests live:** `test/core/` (config, markdown parser, text),
  `test/features/<feature>/` (cubits and widgets), `test/corpus/` (sync
  guard), `test/architecture/` (no-literals), `test/fixtures/corpus/` (copies of
  real client layouts), `integration_test/` (simulator only).
- **Widget tests** pump the app with `pumpLexomasticon(tester, size:, keyboard:,
  config:, corpus:, importer:)` from `test/helpers/pump_app.dart`. It loads the
  real corpus (`kTestCorpus`) unless you pass a `FixedCorpusRepository`.
- **Sizes:** `kIpadPortrait` 834×1194, `kIpadLandscape` 1194×834 and the compact
  window, each with the keyboard off and on (`home_canvas_layout_test.dart`).
- **Keys:** find widgets by `UiKeys.*` (`lib/app/ui_keys.dart`), never by text
  that can change. Compare copy against the constants in `tokens_copy.dart` /
  `design_panel_spec.dart`.
- **Assertions:** measured rects and relationships (above, inside, centred),
  never absolute pixel sizes of text. No goldens.
- **External services:** widget tests use `NoImageSearch` or a fake
  `imageSearch` factory and a memory `ImportedCorpusStore`. Only
  `integration_test/` hits the real network and disk. Live Brave checks skip
  (`markTestSkipped`) when `.env` has no key.
- **New parser layouts:** copy the client's real file into
  `test/fixtures/corpus/` and test against it, plus a synthetic edge case.
- **New logic** (branch, loop, parser rule) leaves at least one test. A bug fix
  starts with a failing test.

## 8. Rules learned over time

- **Stale builds caused both M2 rejections.** The code was fine; the build was
  older than Gerard's files. Before any build: sync the corpus, check the
  count, and say in the delivery note which build has which files.
- **The corpus cache.** If `flutter test` still sees the old file count after
  `dart run tool/sync_corpus.dart`, delete `build/unit_test_assets`.
- **`stdout.writeln` from the app doesn't reach the host log** in integration
  tests. Use `debugPrint` for markers.
- **A second `enterText` in an integration test can type nothing.** Tap the
  search field first, then enter text.
- **Pick test words that exist.** Check `assets/corpus/` first. `stratagem`
  isn't there; `deception` and `acumen` are.
- **A new nullable parameter beats a `''` default** in presentation code. An
  empty-string literal trips the no-literals test.
- **The key flow is one line.** The Sync Corpus build phase copies only the
  `BRAVE_KEY=` line from `.env` into `assets/env/brave_key`. Before
  committing, grep the staged diff for the key and confirm 0 hits.
- **Gerard writes in a grand register and often pastes AI text.** Before
  calling something a bug, read the ask through `.client/glossary.md` and the
  chat. The real request is usually small.
- **Out-of-scope requests are logged, not built.** Several of his asks arrived
  mid-milestone as "lock in"; they were quoted separately. A review that finds
  them built is a P1 process finding.
- **His device is the judge.** Run milestone checks on the iPad Pro 11-inch
  (M5) simulator first; other sizes are extras.

Add a line here whenever a review misses something or flags a false alarm:
what happened, and the rule that would have caught it.
