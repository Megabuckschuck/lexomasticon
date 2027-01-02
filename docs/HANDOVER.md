# Lexomasticon: Handover Guide

For Gerard. This guide shows what you can change yourself, where to change it,
and when you need a Mac.

## 1. Three ways to change things

| How | What for | What you need | When you see it |
|---|---|---|---|
| **A. Design Panel** | Colours, sizes, wording, what shows | Your iPad | Straight away, on that iPad only |
| **B. GitHub: content** | Your words and your Extras pages | A browser | Extras on the web: a few minutes. In the app: the next build |
| **C. GitHub: app code** | How the app itself looks and works | A browser to edit, **a Mac to build** | The next build |

**A build** is a new version of the app, made on a Mac and sent to TestFlight or
the App Store. Editing a file on GitHub never changes an app that is already
installed.

## 2. Changing the look on your iPad (A)

Press and hold the LEXOMASTICON title. The Design Panel has the accent and
colours, what shows or hides, the wording, text sizes, spacing, and the search
bubble and layout. **Reset all changes** puts everything back.

These changes stay on that one iPad. To make one permanent for everybody, see
section 5.

## 3. Your words (B)

| I want to… | Do this |
|---|---|
| Add words | Put the `.md` file in `funnel/inbox`. The funnel splits it, checks it and adds the words. Steps: `funnel/README.md` |
| Correct a word | Open its file in the main folder (for example `acumen.md`), tap the pencil, edit, then **Commit changes** |
| Remove a word | Open its file, tap **…**, then **Delete file** |
| Write a word in the right layout | Give Copilot `funnel/COPILOT-PROMPT.md` |
| See which words to write next | `funnel/next-words.md` |
| See every word you have | `funnel/library-words.md` |
| Change how the funnel behaves | `funnel/settings.md` |
| Add a word to one iPad without a build | Design Panel → Words → **Add words from Files…** |

`funnel/library-words.md` is rewritten only when the funnel runs. After you
correct or remove a word by hand, refresh it: on GitHub open **Actions**, choose
**funnel**, then **Run workflow**.

Leave the folder `assets/corpus` alone. It is an automatic copy of your words,
and anything you change there is overwritten.

## 4. Your Extras pages (B)

Each Extras page is one `.html` file in the main folder.

- **Add or change a page:** upload or edit the `.html` file in the main folder.
- **Change its card** (name, description, colour, order): edit `index.html`.
- **Keep everything inside the one file.** In the app, Extras work offline. They
  can't load anything from the internet, open another page, or read the app's
  word library. The same page on the web can, so a page may work on the web and
  not in the app. The trawl page and live currency rates are examples.
- Leave `assets/extras` alone. It is an automatic copy.

**Extras and the app's own pages are separate.** Colour Search, Poetry Corner,
search and The Works are built into the app; they are not web pages. An Extras
page can't open them or send them anything unless a link is added to the app
code.

## 5. The app itself (C)

The app is written in Flutter (the language is Dart). All of it is in the `lib`
folder.

### Safe to change: one value at a time

These files hold settings, not logic.

| I want to change… | File |
|---|---|
| Any default colour, size, spacing or wording, for everybody | `lib/core/design/design_defaults.dart` |
| Wording on the Colour Search page | `lib/core/design/tokens_colour.dart` |
| Wording in Poetry Corner | `lib/core/design/tokens_poetry.dart` |
| Which headings in your files feed the definition and Related Entries | `lib/core/markdown/section_aliases.dart` |

`docs/SETTINGS_GUIDE.md` lists each setting by its name, what it does and its
value today. Find the setting there first, then search for its name in the file.

Worked example, making the tagline bigger for everybody:

1. Try the size in the Design Panel until you like it.
2. Open `lib/core/design/design_defaults.dart` on GitHub and tap the pencil.
3. Find `taglineFontSize` and change only the number. Keep the comma after it.
4. Tap **Commit changes** and write a short note of what you changed.
5. It shows in the next build.

### Needs a developer

Changing these without testing can stop the app from building or opening.

| Part of the app | Where it lives |
|---|---|
| Home page | `lib/features/home` |
| Search and the word list as you type | `lib/features/search`, `lib/features/corpus/domain/word_search.dart` |
| A word's page and The Works | `lib/features/entry` |
| Reading your word files | `lib/core/markdown` |
| Colour Search | `lib/features/colour` |
| Colour names list | `lib/features/colour/domain/ntc_colour_names.dart` |
| Poetry Corner | `lib/features/poetry`, `ios/Runner/PoetryChannel.swift` |
| See Images | `lib/features/images` |
| Extras | `lib/features/extras` |
| Recent History | `lib/features/recent_words` |
| Design Panel rows | `lib/core/design/design_panel_spec.dart` |
| The word funnel | `lib/features/funnel`, `tool/funnel.dart`, `.github/workflows/funnel.yml` |
| iPad settings, app name and icon | `ios` |

The full technical guide for a developer is `docs/development.md`.

## 6. Making a build (needs a Mac)

You need:

- a Mac with Xcode 27, Flutter 3.41.6 and CocoaPods
- a paid Apple Developer account
- your Brave Search key, for See Images. It is never stored on GitHub. On the
  Mac, make a file named `.env` in the main folder with one line:
  `BRAVE_KEY=your key`. Without it the app works, but See Images shows a "not
  available" note.

Steps, in the project folder on the Mac:

1. Get the newest files: `git pull`
2. Look up the last build number in App Store Connect, under **TestFlight**. In
   `pubspec.yaml`, set the number after the `+` in `version:` to one higher.
   Apple refuses a build number it has seen before.
3. Copy in your newest words and pages: `dart run tool/sync_corpus.dart`
4. Check everything: `flutter analyze`, then `flutter test`. Stop if either
   reports a problem.
5. Save the new number and the copied words to GitHub. Run `git status` first:
   the list should show only `pubspec.yaml` and files in `assets/corpus` and
   `assets/extras`. `analysis_options.yaml` may be there too: Flutter changes it
   by itself, so leave it out. Then, with your own build number:
   - `git add pubspec.yaml assets/corpus assets/extras`
   - `git commit -m "Build 33"`
   - `git push`

   If GitHub refuses the push, something new arrived meanwhile. Run
   `git pull --rebase --autostash`, then steps 3 and 4 again. If step 3 changed any files,
   save them with `git add` and `git commit` as above. Then `git push` again.
   Go on only once the push works.
6. Prepare the build: `flutter build ios --release --config-only`
7. Open `ios/Runner.xcworkspace` in Xcode, choose **Any iOS Device**, then
   **Product → Archive**.
8. In the window that opens, choose **Distribute App**.

Test builds currently go out through the developer's Apple account. Publishing
under your own Apple account needs a one-time change of signing team, and
possibly of the app's identifier, in Xcode.

## 7. If something goes wrong

- **Undo a change:** open the file on GitHub, tap **History**, and open the
  version from before. Copy its text back in, then commit.
- **The installed app is safe.** A mistake on GitHub can't break an app people
  already have. It can only affect the next build and your web pages.
- **Nothing checks your app code on GitHub.** The funnel checks words only. Code
  is checked when someone runs step 4 above.
- **A word is missing from the app:** the build may be older than the word, or
  the file may be in the wrong layout. Words waiting for you are on the **Funnel
  review** issue.

## 8. Please don't change

- `assets/corpus` and `assets/extras` (automatic copies)
- `assets/config/design_overrides.json` (keep it as `{}`)
- The colour names credit line on the Colour Search page (the licence for the
  names requires it)
- Your Brave key: never put it in any file on GitHub
