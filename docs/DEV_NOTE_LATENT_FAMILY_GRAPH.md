markdown
# DEVELOPER NOTE: Latent Domain & Family Graph Traversal (Zero-Build Dynamic Indexing)

## Objective
Enable users to surface domain-clustered subsets of the Lexomasticon vault (e.g., *legalese*, *medical/clinical*, *geomorphic*, *philosophical*, *botanical*) on demand without requiring manually maintained static index files or duplicate YAML category tagging across the 50,000-word corpus.

## Core Principle: "Lying in Wait"
Every `.md` seed file (Edition 1.4 / Dense Obsidian Unified Format) already contains intrinsic semantic hooks and relational graph edges. Instead of hardcoding static category lists, the search/query engine should passively index these existing fields at ingestion and activate them dynamically when cued by a user query.

## Intrinsic Extraction Hooks Already Present in Every Seed

1. **Subtitle Classification Line (Line 10)**
   - **Pattern:** `*{word} ({pos}) • /{ipa}/ • **{count} Letters • {Domain & Functional Descriptor} • Lexomasticon Continuum Seed***`
   - **Example:** `*nehrung (noun) • /ˈneɪrʊŋ/ • **7 Letters • Geomorphological & Coastal Noun • Lexomasticon Continuum Seed***`
   - **Engine Rule:** Tokenize the middle descriptor segment (`Geomorphological & Coastal Noun`, `Clinical & Affective Noun`, `Structural & Epistemic Adjective`) into searchable domain facets.

2. **Lexical Family Node & Edges (`### lexical family`)**
   - **`* **Root**:`** — Captures etymological lineage (e.g., *Latin dominus*, *Greek phobos*, *Greek epistēmē*).
   - **`* **Related Entries**:`** — Contains `[[Wikilink]]` graph edges (`[[Ironclad]] • [[Inviolable]] • [[Indisputable]]`).
   - **`* **Family Theme**:`** — Contains bullet-delimited thematic tags (`Structural Integrity • Armored Defense • Logical Certainty • Invariance`).

3. **Contextual Usage Register (`### usage examples`)**
   - **`* **Commercial Usage**:`** / **`* **Academic Usage**:`** / **`* **Historical Usage**:`**
   - **Engine Rule:** Secondary full-text weighting for domain-specific terms (e.g., *agreement, counsel, jurisprudence* for legal; *clinical, vestibular, phobia* for medical).

## Query Activation Logic (Subliminal Graph Expansion)
When a user queries a domain cue (e.g., `"legalese"`, `"medical"`, `"geomorphic"`, `"phobias"`, `"legal certainty"`):

1. **Direct Facet Match:** Match stem/synonym of the user's domain cue against the indexed **Subtitle Descriptor** and **`Family Theme`** tokens.
2. **1-Hop & 2-Hop `[[Wikilink]]` Traversal:** Automatically traverse the `**Related Entries**` graph edges outward from high-confidence matches, weighting adjacent nodes by shared `Family Theme` overlap.
3. **Continuum Matrix Alignment (Optional):** Surface the matched anchor words alongside their `(7) Baseline Anchor` or `(1–15)` continuum neighbors so the user experiences a living, connected constellation rather than a flat alphabetical list.

## Implementation Summary
- **Authoring Impact:** Zero changes required to the Edition 1.4 `.md` seed template.
- **Scalability:** Scales automatically from current seeds to 50,000+ entries as new `.md` files are committed to `main`.
Use code with caution.
