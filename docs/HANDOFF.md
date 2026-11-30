# Lexomasticon: Handoff Notes (Milestone 4)

What the app does today, how to keep it running, and what Milestone 4 checked.
The full developer guide is `docs/development.md`; every adjustable setting is
in `docs/SETTINGS_GUIDE.md`.

## What's in the app (Milestones 1–4)

- Home: title, tagline, search, Recent History (newest first, 10 words by default, set
  in the Design Panel, a week each), the entry counter, and the `< X >` bar.
- Entry page: The Surface (title, part of speech, definition, Related Entries)
  and With The Works (every section of the file). Encyclopedia, adage and
  phrase entries show The Surface only.
- Links: Related Entries and words in The Works open the linked entry. A
  word with no file of its own shows a short notice.
- Design Panel: long-press the title. Changes are saved on the iPad.
- Search finds a word by its title or file name, ignoring case, spaces,
  hyphens, apostrophes, a trailing full stop or question mark, and a plural
  `s`/`es` ("aspersions" opens "aspersion"). A miss suggests words that start
  the same way.

## Adding or changing words

1. Add or edit a `.md` file at the top of the repo (Epicheirema layout; see
   `template.md`). Keep the file name in lower case with hyphens.
2. The next iOS build picks it up automatically (the Sync Corpus build step).
3. The title is the file's `##` heading. A heading that differs from the file
   name still works when it is the file's only `##` heading.
4. To check a file before a build: `dart run tool/sync_corpus.dart`, then
   `dart run tool/corpus_report.dart` (one line per file: title, definition,
   related count, warnings).

Files in `docs/` are not read by the app.

## Building

- Checks: `dart format lib test`, `flutter analyze`, `flutter test` (all must
  pass; delete `build/unit_test_assets` if the test sees an old word count).
- TestFlight: Xcode Organizer, see `docs/development.md` section 6. The
  developer uploads; the bundle id and signing team are fixed.

## Milestone 4 QA (29 Oct 2026)

| Check | Where | Result |
|---|---|---|
| Code checks | Mac | format clean, analyze clean, 297 tests pass |
| Every entry (81) by title and by file name, Surface and Works, scrolled to the end | iPad Pro 11" (M5) simulator, portrait | 162 opens, 0 errors, 0 overflows |
| Search edge cases: empty, spaces, mixed case, punctuation, plurals, emoji, 3,000 characters | simulator + tests | pass (fixed: full stop, plurals, long paste) |
| Heading/file-name mismatches (aspersion, lamyridine, arfarfan'arf) | simulator + tests | pass (fixed: arfarfan'arf title and part of speech) |
| Links, `< X >`, Home, edge swipe, Recent History, counter = 81 | simulator | pass |
| Recent History and Design Panel survive a restart | simulator | pass |
| Speed (debug build) | simulator | library ready ~1.1 s after launch; a search opens in under 0.1 s; parsing all 81 files ~150 ms |
| Landscape, keyboard up, compact window | widget layout tests (`home_canvas_layout_test.dart`) | pass |
| Landscape and keyboard on a device | real iPad | **to confirm on the next TestFlight build** (the headless simulator can't rotate or show the on-screen keyboard) |

## Known limits

- "lampyridine" (the old spelling) finds nothing: suggestions only match the
  start of a word. Spelling-tolerant search is not in the plan.
- A file that lists its own word in Related Entries shows it as a link to
  itself.
- `<` walks back through every word viewed this session, across searches.

## Next (Milestone 5, not started)

Runtime `.md` import on the iPad (single and bulk, with a report of files that
can't be read) and "See Images" (4–5 web images per word, nothing stored,
needs the client's Brave Search API key).
