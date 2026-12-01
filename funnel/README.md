# The word funnel

New words come in here, get checked, and wait for your tick before they join the library.

## On the iPad

1. **Add words.** Put one or more `.md` files in `funnel/inbox/`: in Safari, open the folder on
   GitHub and choose Add file → Upload files, or push them from Working Copy. A file can hold one
   word or many.
2. **Wait a minute or two.** Each word is split into its own entry, checked, and listed on the
   **Funnel review** issue (Issues tab). Words with a problem show what to fix.
3. **Tick to approve.** Tick a word on the Funnel review issue. It moves to the library and appears
   in the next build.
4. **Fix before ticking.** Each waiting word is in `funnel/review/<id>/entry.md`. Edit it in Working
   Copy and push; it is checked again when you tick it.
5. **Saved a word twice?** Nothing to do: a newer upload of a word still waiting replaces the older
   one, and an exact copy of a word you already have is ignored. Two copies uploaded together in
   different files both wait, so you can pick.
6. **Already in the library?** It is listed first, under "Already in the library". Its line says so. Tick it to replace the library copy, or tick the
   `discard` line under it to throw the new upload away.
7. **Reject.** Delete the word's `funnel/review/<id>` folder.

## Files here

- `COPILOT-PROMPT.md`: the prompt to give Copilot, with the template and an example entry.
- `prompt-example.md`: the example entry the prompt is built from (your filiopietistic layout).
- `next-words.md`: words your entries mention that have no entry yet. Use it as the next batch.
- `settings.md`: `Next list limit: 50` sets how many words `next-words.md` lists.
- `added.md`: how many words your ticks have moved into the library (also shown at the top of
  the review list).
