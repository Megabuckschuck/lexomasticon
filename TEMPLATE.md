# Lexomasticon Entry Template

Every word lives in **its own file**, named after the word in lowercase with hyphens for spaces (for example `epicheirema.md` or `red-herring.md`). Copy the block below into a new file, fill it in, and delete any section you don't need. The app shows missing sections as empty, it doesn't break.

## Rules

1. **Front matter first.** The file must start with `---` on line 1. Nothing goes above it.
2. **The title is the word itself**: `# epicheirema`. No emoji, no "Lexical Entry:" prefix.
3. **Section headings are plain**: `## Etymology`, not `## 1. Etymology`. Use the exact headings shown below so the app can find each section.
4. **Links to other words use double brackets**: `[[syllogism]]`. The word inside the brackets must match another file's name, so `[[syllogism]]` points to `syllogism.md`. A link to a word that has no file yet still displays, but shows that the entry isn't written yet.
5. **Tags go without `#`**: `tags: [encyclopedia]`, not `tags: [#encyclopedia]`.
6. **No extra lines**: nothing after the last section. Remove any `markdown` or "Use code with caution." lines copied from a chat window.

## Front-matter fields

| Field | Values | What it does |
|---|---|---|
| `type` | `lexical_seed`, `encyclopedia`, `adage`, `phrase` | `lexical_seed` is a standard word entry. The other three are Surface-only entries: The Works is hidden. |
| `tags` | list, e.g. `[logic, rhetoric]` | Free tags. Adding `encyclopedia`, `adage` or `phrase` here also hides The Works. |
| `is_proper_noun` | `true` / `false` | `false` makes the title display in lowercase (Case Flattening Filter). `true` keeps capitals, e.g. `Socrates`. |
| `part_of_speech` | e.g. `noun`, `verb`, `adjective` | Shown under the title on the Standard page. |

## Copy from here

```markdown
---
type: lexical_seed
tags: [logic, rhetoric]
is_proper_noun: false
part_of_speech: noun
---

# epicheirema

## Elementary Definition
A reasoned argument used to support a conclusion.

## Etymology
From Greek *epicheirēma*, meaning an attempt, attack or undertaking.

## Definitions
- **Elementary:** A reasoned argument used to support a conclusion.
- **Standard:** A syllogism in which one or both premises carry their own supporting proof.
- **Advanced:** A layered argumentative structure where each premise is fortified before the conclusion is drawn.
- **Lexomasticon:** Our house definition goes here.

## Usage
- **Historical:** "The orator built his case as a chain of epicheiremata."
- **Commercial:** Example sentence.
- **Academic:** Example sentence.
- **Lexomasticon:** Example sentence.

## Synonyms
[[syllogism]], [[enthymeme]], [[argument]]

## Antonyms
[[non-sequitur]], [[fallacy]]

## References
[[formal-logic]], [[rhetoric]]

## Related Entries
[[thought]] • [[reason]] • [[argument]] • [[structured-argument]]

## Morse Code
. .--. .. -.-. .... . .. .-. . -- .-

## Translations
- **Latin:** epichirema
- **French:** épichérème
- **German:** Epicheirem
- **Spanish:** epiquerema

## Continuum Trail
[[thought]] → [[reason]] → [[argument]] → [[structured-argument]] → [[epicheirema]] → [[formal-logic]] → [[persuasion]]
```

## Surface-only entries (encyclopedia, adage, phrase)

These show on the Standard page only. Keep them simple:

```markdown
---
type: encyclopedia
tags: [encyclopedia, geography]
is_proper_noun: true
part_of_speech: proper noun
---

# Byzantium

## Elementary Definition
The ancient Greek city on the Bosporus, later Constantinople and today Istanbul.

## Related Entries
[[constantinople]] • [[istanbul]]
```

A linked word that points to a Surface-only entry opens on its Standard page, since it has no Works view.
