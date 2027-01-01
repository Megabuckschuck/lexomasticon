# Lexomasticon: Settings Guide (Milestones 1 and 2)

This guide shows where each visual setting on the home canvas and the entry
page lives.

## 1. One place controls the look

Every word, size, gap and colour on the home canvas and the entry page comes
from one file:

```
lib/core/design/design_defaults.dart
```

Nothing is typed into the screens themselves. The screens only *read* these
settings, so changing a value here changes it everywhere it is used.

## 2. Changing the look on your iPad: the Design Panel

**Press and hold the LEXOMASTICON title** to open the Design Panel. It slides up
over the lower part of the screen, so you can see each change on the canvas as
you make it:

- **Accent and colours:** crimson or purple, and every colour as a `#RRGGBB` code
- **Show or hide:** flavour text (ON/OFF), top links, search icon, the word
  "Home", the entry counter, capitals and italics
- **Wording:** title, tagline, flavour text, the three top-link labels, Home
  label, counter wording, the "no entry" message, the entry page labels and the
  With The Works button
- **Text:** sizes, weights, letter spacing and line spacing, including the entry
  title and definition sizes
- **Spacing** and **search bubble and layout:** gaps, margins, bubble size and
  how high the title sits

Changes are saved on the iPad and are still there after the app is closed.
**Reset all changes** returns everything to the values in this guide. Tap
**Done** to close the panel.

To make a change permanent for every iPad (for example after you settle on
final values), send the values and they are written into a new build.

*Technical note (for the developer):* the panel's saved edits are a partial
override stored on the device (`DesignEditsStore`), applied on top of the
defaults and the bundled override below. The panel's rows are listed in
`lib/core/design/design_panel_spec.dart`. For a permanent change, edit
`design_defaults.dart`, or put only the changed values in `assets/config/design_overrides.json`, for example:

```json
{ "accent": "purple", "typography": { "taglineFontSize": 28 } }
```

Colours in that file are written as `#RRGGBB` (for example `#1C1F24`). Any
value that is missing or mistyped is ignored and the default is kept. Then a new
TestFlight build is uploaded.

## 3. Map of the canvas

```
+--------------------------------------------------------------+
|              Link 1      Link 2      Link 3            [B]   |  Canopy
|                [Flavour text placeholder]              [C]   |
|                                                              |
|              L E X O M A S T I C O N                   [D]   |  Center Stage
|              A word engine like no other               [E]   |
|                                                        [F]   |  (double-space gap)
|            (                                   )       [G]   |  Search bubble
|                                                              |
|                         [H] Home              - entries [H] |  Ground Layer
+--------------------------------------------------------------+
   Colours and accent: [A] · Typography globals: [I] · Layout: [J]
```

## 4. Settings by area

Setting names are written as `group.name` (for example `copy.tagline`).

### A. Colours and accent

| Element | Setting | Current value | Effect |
|---|---|---|---|
| Background | `colors.background` | `#1C1F24` | Dark slate-charcoal canvas |
| Search bubble fill | `colors.surface` | `#262A31` | |
| Search bubble outline | `colors.border` | `#3A3F47` | Outline when not in use |
| Title, typed text | `colors.textPrimary` | `#E6E4DF` | Off-white |
| Canopy links, Home | `colors.textSecondary` | `#B4B8BE` | Silver-grey |
| Flavour text, counter, notes | `colors.textMuted` | `#8C9199` | Quieter grey |
| Related Entries box outline | `colors.familyBoxBorder` | `#3A3F47` | Entry page box |
| Entry word (opens the definition) | `colors.entryHeadword` | `#EF5A5F` | Entry page; also the entry's own word in the Continuum Trail |
| Links to other words | `colors.entryLink` | `#FF7A73` | Underlined; words with no entry use `colors.textMuted` |
| Greyed-out `<` and `>` | `colors.navDisabled` | `#4A4F57` | Nothing to go back or forward to |
| Recent Words menu outline | `colors.menuBorder` | `#6B717C` | History menu |
| Recent Words menu position: shift right / gap above the button | `sizes.recentMenuShiftX`, `sizes.recentMenuLift` | `24`, `8` | History menu |
| Recent History: height of each word row | `sizes.recentItemHeight` | `36` | History menu |
| Recent History: how many words it keeps | `layout.recentWordsMax` | `10` (Design Panel: 5–30) | History menu |
| Crimson accent | `colors.accentCrimson` | `#C2414B` | Muted crimson |
| Purple accent | `colors.accentPurple` | `#8B6CEF` | Obsidian-like purple |
| **Which accent is used** | `accent` | `crimson` | `crimson` or `purple` |
| Selection highlight strength | `colors.selectionOpacity` | `0.35` | |
| Button press shade | `colors.pressedOverlayOpacity` | `0.08` | |

The accent colours only the tagline, the search bubble outline while the bubble
is selected, the text cursor and the text selection. To compare crimson and purple, flip `accent`
between `crimson` and `purple`. That one value is all it takes.

### B. Canopy links

| Element | Setting | Current value |
|---|---|---|
| Link labels | `copy.canopyLinks` | `Link 1 · Link 2 · Link 3` |
| Show / hide the links | `toggles.showCanopyLinks` | `false` (hidden until you supply the links) |
| Link text size / weight / tracking | `typography.canopyLinkFontSize`, `canopyLinkFontWeight`, `canopyLinkTrackingEm` | `15`, `500`, `0.02` |
| Gap between links (the button padding adds 12 on each side, so labels sit 28 apart) | `spacing.canopyLinkGap` | `4` |
| Space above the canopy | `spacing.canopyTop` | `16` |
| Padding inside buttons (left/right; sets the size of the tap highlight on every button) | `spacing.buttonPaddingH` | `12` |

**The labels "Link 1 · Link 2 · Link 3" are placeholders awaiting your labels.**
The links don't navigate anywhere in this milestone.

### C. Flavour text

| Element | Setting | Current value |
|---|---|---|
| The wording | `copy.flavourText` | `[Flavour text placeholder]` |
| **ON / OFF switch** | `toggles.showFlavourText` | `false` (hidden until you supply the text) |
| Size / italic | `typography.flavourFontSize`, `flavourItalic` | `15`, `true` |
| Gap under the links | `spacing.canopyFlavourGap` | `4` |
| Maximum lines | `layout.flavourMaxLines` | `2` |

**The current wording is placeholder copy.**

### D. Title

| Element | Setting | Current value |
|---|---|---|
| The word | `copy.title` | `Lexomasticon` |
| Capitals | `typography.titleUppercase` | `true` |
| Size / weight | `typography.titleFontSize`, `titleFontWeight` | `52`, `700` (bold) |
| Letter spacing ("double tracking") | `typography.titleTrackingEm` | `0.45` |
| What VoiceOver reads | `copy.titleSemanticsLabel` | `Lexomasticon` |

Note: in portrait the title's size is limited by the screen width. If a larger
size is set than fits, the title is shrunk to fit rather than cut off.

### E. Tagline

| Element | Setting | Current value |
|---|---|---|
| The wording | `copy.tagline` | `A word engine like no other` |
| Size | `typography.taglineFontSize` | `24` |
| Italic / weight | `typography.taglineItalic`, `taglineFontWeight` | `true`, `400` |
| Space between title and tagline | `spacing.titleTaglineGap` | `0` |

Notes:
- The job post asks for "Size 6". That is too small to read on an iPad if taken
  literally, so the tagline starts at a comfortably readable size. It is one
  setting to adjust after you see it on the iPad.
- The tagline uses the accent colour; the default crimson is the "red".
- Below about size 24 the crimson should be lightened (for example `#D4626A`) to
  stay easy to read.

### F. Double-space gap

| Element | Setting | Current value |
|---|---|---|
| Gap between header and search bubble | `spacing.headerToSearchGapLines` | `2` lines |

The gap is measured in lines of body text: 2 lines × body size 18 × line
spacing 1.5 = 54 points.

### G. Search bubble

| Element | Setting | Current value |
|---|---|---|
| Maximum width | `sizes.searchMaxWidth` | `584` |
| Width as a share of the content area | `layout.searchWidthFraction` | `0.8` |
| Height / corner roundness | `sizes.searchHeight`, `searchCornerRadius` | `52`, `26` |
| Outline thickness (idle / typing) | `sizes.searchBorderWidth`, `searchFocusedBorderWidth` | `1`, `1.5` |
| Hint text inside the bubble | `copy.searchHint` | empty |
| Magnifier icon | `toggles.showSearchIcon` | `true` (`false` = a fully empty bubble) |
| Magnifier icon size | `sizes.searchIconSize` | `20` |
| Typed text size | `typography.searchFontSize` | `18` |
| Message when a word has no entry | `copy.searchNotFound` | `No entry for "{query}" yet.` |
| How many suggestions a miss offers | `layout.suggestionLimit` | `5` (`0` = none) |
| Gap between suggested words | `spacing.suggestionGap` | `4` |
| Drop-down: letters before it opens | `layout.predictiveFrom` | `4` (Design Panel: 2–6) |
| Drop-down: words above the closest when it opens | `layout.predictiveBefore` | `5` (Design Panel: 0–20) |
| Drop-down: words found by meaning | `layout.predictiveMeanings` | `12` (Design Panel: 0–40, `0` = none) |
| Drop-down: row height / greatest height | `sizes.predictionRowHeight`, `sizes.predictionsMaxHeight` | `40`, `420` (Design Panel) |
| Drop-down: its two headings | `copy.closestWords`, `copy.meaningMatches` | `Closest words`, `In the meaning` |
| Drop-down: page height below which the title makes way | `layout.predictiveTitleMinHeight` | `640` |
| Message if the library can't be loaded | `copy.searchLibraryUnavailable` | `The library couldn't be loaded.` |
| Message text size / gap below the bubble | `typography.noticeFontSize`, `spacing.searchToNoticeGap` | `15`, `16` |

The drop-down lists every word that has its own page, A to Z. It opens at the
closest word, in crimson, and scrolls both ways through the whole library. Beside it, "In the meaning" lists words whose definitions,
lexical family or synonyms contain what was typed (`brim` finds
`adimpleate`). A slip that fits one word opens that word (one letter off
in a word of six letters or more, with the first letter right); anything less certain is offered
instead. A real English word is never
swapped for another.

`{query}` is replaced by the word that was typed. A search ignores capitals,
and treats spaces and hyphens alike (`bidiurnal seismic pulse` finds
`bidiurnal-seismic-pulse`). When nothing matches, words that start with what was
typed are offered below the message; tapping one opens it.

### H. Ground Layer (Home, Recent Words and entry counter)

| Element | Setting | Current value |
|---|---|---|
| Home label | `copy.homeLabel` | `Home` |
| Home position | `layout.homeAnchorAlignment` | `center` (or `start`) |
| Show the word "Home" next to the icon | `toggles.showHomeLabel` | `true` (`false` = icon only) |
| Home text size / weight | `typography.homeLabelFontSize`, `homeLabelFontWeight` | `14`, `500` |
| Home icon size | `sizes.homeIconSize` | `20` |
| The `< X >` bar, top-right of every page (no X on the search page): icon size / VoiceOver labels | `sizes.exitIconSize`, `copy.navBackSemanticsLabel`, `copy.exitSemanticsLabel`, `copy.navForwardSemanticsLabel` | `32`, `Previous word`, `Close and return home`, `Next word` |
| Recent Words button label (tooltip and VoiceOver) | `copy.recentWordsLabel` | `Recent History` |
| Recent Words when the list is empty | `copy.recentWordsEmpty` | `No recent history yet` |
| Counter wording | `copy.entryCounterFormatOne`, `entryCounterFormatMany` | `{count} entry`, `{count} entries` |
| Counter before the real count exists | `copy.entryCounterPlaceholder` | `— entries` |
| Counter as read by VoiceOver | `copy.entryCounterSemanticsFormatOne`, `entryCounterSemanticsFormat`, `entryCounterSemanticsPlaceholder` | `{count} entry in the library`, `{count} entries in the library`, `Entry count not available yet` |
| Counter size | `typography.counterFontSize` | `13` |
| Show / hide the counter | `toggles.showEntryCounter` | `true` |

`{count}` is replaced by the number of entries. Home is always visible; there is
no setting to hide it. The counter shows the total number of entries in the
library, counted once the library has loaded (a moment after the app opens);
until then it shows the placeholder.

The history button beside Home opens **Recent History**: the last words
(10 by default; "Recent History: number of words" in the Design Panel, 5–30)
searched or tapped as links, newest first, with no repeats. A word with no entry
is not added. Each word drops off a week after it was last used.
Tapping a word opens its entry again, from the home page or from an entry page. The button uses the Home icon size and colour. The list is
kept on the iPad only.

**`< X >`.** On an entry page, `<` steps back through the words opened since
leaving Home and `>` steps forward again; each is greyed out when there is
nowhere to go. Each word comes back the way it was left (on The Surface or in
The Works). X, Home and the iPad's swipe-back all return to the search page;
the trail is kept. On the search page the bar shows `<` and `>` without the X
(there is nothing to close): `<` reopens the last word viewed and `>` stays
greyed out. A word searched from there is added to the trail. Opening a new
word after going back drops the words that were ahead, as in a web browser.
iPadOS doesn't let an app close itself; people leave by swiping up.

### I. Typography globals

| Setting | Current value | Effect |
|---|---|---|
| `typography.fontFamily` | system font (SF Pro) | Works offline; nothing to download |
| `typography.bodyFontSize` | `18` | Base text size |
| `typography.bodyLineHeight` | `1.5` | Line spacing for all regular text |
| `layout.maxTextScale` | `1.3` | Upper limit for the iPad's larger-text setting |

### J. Layout and orientation

| Setting | Current value | Effect |
|---|---|---|
| `layout.contentMaxWidth` | `760` | Maximum width of the centre column |
| `spacing.screenHorizontal` | `32` | Side margins |
| `layout.centerStageBiasPortrait` | `-0.25` | How high the centre block sits in portrait (-1 = top, 0 = middle) |
| `layout.centerStageBiasLandscape` | `-0.15` | Same, in landscape |

Portrait and landscape both re-lay out live when the iPad is rotated.

### K. Entry page (The Surface)

Searching a word opens its full-canvas Standard page. The top links, Home,
Recent Words and the counter stay in place; the entry scrolls between them when
it is long.

| Element | Setting | Current value |
|---|---|---|
| Title size / weight | `typography.entryTitleFontSize`, `entryTitleFontWeight` | `40`, `700` (bold) |
| Text size (part of speech, definition, Related Entries) | `typography.entryBodyFontSize` | `18` |
| Part-of-speech line | `copy.entryPartOfSpeechFormat` | `{word} ({pos})` |
| Definition label | `copy.entryDefinitionLabel` | empty (no label) |
| The word that opens the definition: colour / weight | `colors.entryHeadword`, `typography.entryHeadwordFontWeight` | `#EF5A5F` (brighter crimson, 4.96:1 on the background), `700` (bold); italic when the tagline is |
| Between that word and the definition | `copy.entryHeadwordSeparator` | ` — ` |
| When an entry has no definition (Drought Flag) | `copy.editorialFlagLabel`, `copy.entryDefinitionMissing` | `Editorial Flag`, `Unmapped rare word: definition awaiting editorial input.` |
| Related Entries label | `copy.entryRelatedLabel` | `Related Entries:` |
| Between related words | `copy.entryRelatedSeparator` | ` • ` |
| Related Entries box outline / thickness / roundness | `colors.familyBoxBorder`, `sizes.familyBoxBorderWidth`, `sizes.familyBoxCornerRadius` | `#3A3F47`, `1`, `12` |
| Space inside the box | `spacing.familyBoxPadding` | `16` |
| The button | `copy.entryWorksButton` | `View With The Works` |
| The button once The Works is open | `copy.entryWorksReturn` | `Return to The Surface` |
| See Images button / once open | `copy.entryImagesButton`, `copy.entryImagesHide` | `See Images`, `Hide Images` |
| How many pictures See Images shows | `layout.imageCount` | `5` (1–10 in the Design Panel; extra pictures wrap to a second row when a row gets too narrow to tap) |
| Lines of page title under each picture | `layout.imageTitleMaxLines` | `2` (1–4 in the Design Panel) |
| Buttons in a tapped picture | `copy.imagesOpenSource`, `copy.imagesClose` | `Open source page`, `Close` |
| When a picture's page can't be opened | `copy.imagesOpenFailed` | `Couldn't open the page.` |
| See Images in a build without the key / no connection / nothing found | `copy.imagesNeedKey`, `copy.imagesFailed`, `copy.imagesNone` | `Images aren't available in this version of the app.`, `Images couldn't load. Check the internet connection and try again.`, `No images found for this word.` |
| Space above the title | `spacing.entryTop` | `48` |
| Title to part-of-speech line | `spacing.entryTitleGap` | `4` |
| Between the page's blocks | `spacing.entryBlockGap` | `28` |
| Page opening speed (milliseconds) | `motion.pageTransitionMs` | `300` |

**Case Flattening:** the title is shown in lowercase unless the entry's file
says `is_proper_noun: true`; then it is shown exactly as written in the file.
The files themselves are never changed.

**Always capitalised:** "Lexomasticon" is shown with a capital L everywhere
(titles, definitions, related words, suggestions, Recent Words, the "No entry"
message, and the search box once Search is pressed), however it was typed or
written. The list of such words is `kFixedCaseWords` in
`lib/features/corpus/domain/entry.dart`; adding a word there is a code change.

The labels and text colours follow section A (silver labels, off-white text,
quieter grey for placeholders). The button uses the same style as the top links.

**Related Entries** are links: a word with its own entry is underlined and
opens that word straight into The Works; a word with no entry yet is dimmed, and
tapping it shows "No entry for “word” yet." for a moment without leaving the page.

**Drought Flag:** when an entry has no definition, the page shows an
**Editorial Flag** badge with the placeholder above instead of failing. Empty
sections and empty definition levels in The Works get the same badge.

**See Images:** the pictures come from the web (Brave Search) each time and are
never saved. The Brave key is built into the app, so pictures work on every
iPad with no setup. Design Panel → Words → *Add words from Files…*
adds new word files (one or many, or one file holding many words) and lists what
it added and anything it couldn't read.

**Structural Bypass:** entries whose `type` or `tags` include `encyclopedia`,
`adage` or `phrase` have no With The Works button, and a link to them opens
their Standard page.

### L. With The Works

The button swaps The Surface for the full entry: the title and part of speech
stay, then every section of the file in the order written, with all markdown
symbols removed. The button appears under the title and again at the end, both
reading "Return to The Surface".

- **Definitions** written as `Label: text` items (for example
  `- **Standard:** …`) show as a Definitions Matrix, each label above its text.
  Separate `## Elementary Definition` … `## Lexomasticon Definition` sections
  are grouped into one matrix, labelled with the four level names below. The
  first definition opens with the crimson word.
- **Usage** and **Translations** written as `Label: text` items show as
  labelled rows.
- **Morse Code** and **Translations** start folded; tap the heading to open or
  close them.
- **Synonyms, Antonyms, References** and other lists of links show as a row of
  words.
- **Continuum Trail**: the words joined by arrows. The entry's own word is bold
  crimson; words with an entry open it; the rest are dimmed.
- Any other section (for example the corridor entries' Semantic Silhouette)
  shows as written, with bold and italic kept as styles.
- Text such as `[image_aJCidX.png]` left over from copying out of an AI chat is
  hidden everywhere.

| Element | Setting | Current value |
|---|---|---|
| Definition level names | `copy.levelElementary`, `levelStandard`, `levelAdvanced`, `levelLexomasticon` | `Elementary`, `Standard`, `Advanced`, `Lexomasticon` |
| Section heading size / weight | `typography.sectionHeadingFontSize`, `sectionHeadingFontWeight` | `20`, `600` |
| Bold words and row labels | `typography.entryStrongFontWeight` | `600` |
| Space between sections / heading to text / between paragraphs | `spacing.entryBlockGap`, `sectionHeadingGap`, `paragraphGap` | `28`, `8`, `10` |
| List bullet / indent | `copy.entryListBullet`, `spacing.listIndent` | `•`, `22` |
| Between a bold row label and its text (definitions, usage) | `copy.entryLabelSeparator` | `: ` |
| Between words in link rows and the trail / the trail arrow | `spacing.chipGap`, `copy.trailArrow` | `8`, `→` |
| Folded-section chevron size / VoiceOver hint | `sizes.accordionIconSize`, `copy.accordionSemanticsHint` | `24`, `Double-tap to open or close` |
| Link to a word with no entry: VoiceOver / message on tap / how long it shows (ms) | `copy.entryLinkMissingFormat`, `copy.linkUnavailableNotice`, `motion.linkNoticeMs` | `{word}, no entry yet`, `No entry for “{word}” yet.`, `2500` |
| Empty section or level (under the Editorial Flag) | `copy.sectionAwaitingEditorial` | `Awaiting editorial input.` |

Changes made in `design_defaults.dart` need a new TestFlight build; changes made
in the Design Panel apply at once on that iPad.

### M. Poetry Corner

Every word on the Poetry Corner page sits under `copy.poetry` and can be
changed like the other text.

| Element | Setting | Current value |
|---|---|---|
| Home button and page name | `copy.poetry.buttonLabel` | `Poetry Corner` |
| Italic line under the name | `copy.poetry.header` | `Choose as much or as little as you like. Only your Theme and Style are required to begin.` |
| Hint in the seed field | `copy.poetry.seedHint` | `Type any word, or pick one from the list` |
| Credit for the everyday words (required by their licence) | `copy.poetry.wordsCredit` | `Everyday words: English Speller Database, © 2000-2026 Kevin Atkinson` |
| Field names | `copy.poetry.seedLabel`, `sceneLabel`, `themeLabel`, `meaningLabel`, `styleLabel`, `customStyleLabel`, `toneLabel` | `Seed word`, `Describe the scene`, `Theme (required)`, `Main meaning or feeling`, `Style`, `Custom style`, `Tone` |
| Counter under a field | `copy.poetry.remainingFormat` | `[{count} characters remain]` |
| Style names / tone chips | `copy.poetry.styleRegular` … `styleSonnet`, `tonePlayful` … `toneCalm` | `Regular`, `3-Stanzas`, `Haiku`, `Limerick`, `Sonnet`; `Playful`, `Contrast`, `Sad`, `Calm` |
| Write button / while writing | `copy.poetry.writeButton`, `writing` | `Write poem`, `Writing your poem…` |
| "Not available" notes | `copy.poetry.unavailableDevice`, `unavailableOff`, `unavailableNotReady`, `checkAgain` | see `lib/core/design/tokens_poetry.dart` |
| Box titles | `copy.poetry.shapeTitle`, `noteTitle` | `Verse shape`, `Theme and mood` |
| Left box lines | `copy.poetry.linesFormat`, `stanzasFormat`, `syllablesFormat`, `rhymeFormat` | `Lines: {count} of {expected}`, `Stanzas: {sizes}`, `Syllables (estimate): {list}`, `Rhyme pattern (estimate): {pattern}` |

The seed words in the poem and the Write button use the brighter crimson
(`colors.entryHeadword`, readable at body size; the button has dark text), and
the X uses the accent crimson (`colors.accentCrimson`). The main Poetry Corner
wording (name, line, field names, Write, errors, box titles) can also be
changed on the iPad in the Design Panel's Wording section. Recent History is
not shown on Poetry Corner. Field limits (theme 40, scene and meaning
300 characters) are fixed by the agreed brief, not settings.

### N. Extras

| Element | Setting | Current value |
|---|---|---|
| Home button and page name | `copy.extrasButton` (also in the Design Panel's Wording section) | `Extras` |
| Shown when no page is bundled | `copy.extrasEmpty` | `No extras yet.` |
| Card outline / thickness / roundness | `colors.familyBoxBorder`, `sizes.familyBoxBorderWidth`, `sizes.familyBoxCornerRadius` (shared with the Related Entries box) | `#3A3F47`, `1`, `12` |
| Card background | `colors.surface` | as set |
| Coloured left edge thickness | `sizes.extrasCardEdgeWidth` (Design Panel: "Extras cards: coloured edge thickness", 0–12) | `4` |
| Edge colour when his menu page gives none | `colors.accentCrimson` | as set |

Each page shows as a card. Your `index.html` page is the menu: each card on
it gives that page its name, its one-line description, its edge colour and
its place in the list. A page not on the menu still shows, after the others,
named by its own title (the `<title>` line in its file). The menu page itself
is not listed, nor a file that isn't a whole page. To add a page, put the `.html` file at the top of the repository
next to the word files; the next build includes it.

### O. Colour Search

Opens from the Home button or by typing "Colour search". Every word on the
page sits under `copy.colour`.

| Element | Setting | Current value |
|---|---|---|
| Home button and page name | `copy.colour.buttonLabel` (also in the Design Panel's Wording section) | `Colour Search` |
| Title of the first bubble | `copy.colour.title` | `Colour codes (Hexcode and RGB) matches` |
| Hint in the first bubble | `copy.colour.hint` | `Type a colour, a hexcode or an RGB code` |
| Title of each narrowing row | `copy.colour.narrow` | `narrow colour` |
| Message for an unknown name | `copy.colour.unknown` | as set |
| The five result labels | `copy.colour.reverse`, `selection`, `dark`, `light`, `glossy` | from the colour matrix file |
| The two buttons / copied note | `copy.colour.reuse`, `copyCode`, `copied` | `Search from this colour`, `Copy code`, `Copied {code}` |
| Sample text on the five results | `copy.colour.sample` | `Lexomasticon` |
| Credit for the colour names (their licence needs it; keep it) | `copy.colour.credit` | names the author, his page and the licence |
| Hexcode and RGB text size | `typography.swatchCodeFontSize` (Design Panel) | `11` |
| Swatch width / height (results are twice this) | `sizes.swatchWidth`, `sizes.swatchHeight` (Design Panel) | `128`, `64` |

## 5. Settings outside this configuration, and why

- **Launch screen background** (the colour shown for a moment while the app
  opens) is set in the iOS project, because it appears before the app's own
  settings are loaded.
- **App name and bundle identifier** live in the iOS project settings.
- **App icon** is still a placeholder.

## 6. Later milestones

The configuration is built so that the pages delivered in later milestones of
the current contract (The Works, the image grid) read their visual settings from
this same file.
