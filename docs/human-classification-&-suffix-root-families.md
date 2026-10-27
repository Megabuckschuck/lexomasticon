markdown
== Search Engine Architecture: Human Classification & Suffix Root Families ==

### 1. User Interface & Transition Framework
* The Transition Trigger: The application home page features a standard, empty search bubble UI element. 
* The Gateway String: The user can input the exact string "A person who" into this standard home page search bubble to initialize and unlock the hidden classification search engine engine interface.
* The Specialized Canvas: Once initialized, the application updates the viewport to display the dedicated search engine page, where the search input frame automatically locks and leads with the structural phrase "A person who...".
* The Processing Engine: The system parses the subsequent seed word and passes it through a multi-tiered array matching system (described below) to output all matching human classifications.

---

### 2. Core Suffix Architecture (The Primary Output Wheel)
Where a suffix root family exists for a queried concept, this wheel fires first. The data must be structured cleanly so it can be parsed into programmatic objects (like JSON arrays). 

#### Master Suffix Definitions
* -phile
  * A person who loves, is fascinated by, or is an enthusiast of a specific subject or object.
* -phobe
  * A person who has an intense, irrational fear, hatred, or aversion to a specific subject or object.
* -logist
  * A person who is an academically qualified specialist in the scientific or formal study of a subject.
* -ist
  * A person who practices, holds a belief in, or professionally operates within a specific field.
* -theist
  * A person whose theological belief system or cosmic framework incorporates a specific element as divine.
* -later
  * A person who engages in active, absolute devotion, idolisation, or ritual worship of a specific subject or object.
* -maniac
  * A person with an obsessive, uncontrollable behavioral impulse or clinical passion related to a subject.
* -phage
  * An organism or person that consumes or feeds entirely on a specific substance or object.
* -mancer
  * A practitioner who uses a specific element or subject for magical divination, mysticism, or predicting future events.
* -crat
  * A person who rules, holds institutional authority, or supports a specific system of governance.
* -arch
  * A person who acts as a singular leader, ruler, or chief authority within a specific framework.
* -urgist
  * A worker, creator, or practitioner who actively manipulates or crafts within a specific spiritual or technical field.

---

### 3. Data Exemplars & Seed Formatting
*Engineers Note: To meet engineering compliance, all base search seeds, root mappings, and target output arrays must be handled in strictly lowercase strings before rendering to the front-end UI.*

#### Database Matrix Example 01: Suffix Root Mappings (Wheel 1 Dominant)
When a suffix family applies, the code checks the lookup table, combines the roots, and runs a trimming filter to omit any empty definitions.

##### Seed Lookup: plants
* phytophile
  * A person who loves plants; a plant enthusiast.
* phytophobe
  * A person who has an intense fear or aversion to plants or vegetation.
* botanist
  * A person who is an academically qualified specialist in the scientific study of plants.
* phytotheist
  * A person whose theological belief system sees divine spirits inhabiting plants.
* phytolater
  * A person who actively worships plants, trees, or sacred groves.
* phytomaniac
  * A person with an obsessive, uncontrollable passion for collecting or hoarding plants.
* phytophage
  * An organism or person that feeds entirely on plants (a herbivore or plant-eater).
* phytomancer
  * A practitioner who divines the future or accesses spiritual knowledge through the growth, movement, or patterns of plants.

##### Seed Lookup: stars
* astrophile
  * A person who loves the stars, space, and astronomy.
* astrophobe
  * A person who has an intense, irrational fear of stars, space, or the celestial vault.
* astronomer
  * A scientist who is academically qualified to study celestial bodies, space, and the physical universe.
* astrologist
  * A specialist who studies the movements and relative positions of celestial bodies to interpret their influence on human affairs.
* astrotheist
  * A person who believes that the stars or planets themselves are living gods or divine entities.
* astrolater
  * A person who actively worships the stars or celestial objects.
* astromancer
  * A practitioner who uses the positions of the stars for magical divination and predicting future events.

#### Database Matrix Example 02: Human States & Emotions (Wheel 2 Secondary)
When a queried string relates to human conditions, emotional states, or financial statuses where classical suffixes do not exist, the engine defaults to a secondary synonym/descriptive array wheel.

##### Seed Lookup: penniless or poor
* impecunious
  * A person having little or no money.
* indigent
  * A person suffering from extreme poverty and hardship.
* skint
  * A person who is entirely without money (informal/colloquial).
* pauper
  * A person who is recipient of public charity or completely destitute.

---

### 4. Engineering & Trimming Filter Logic
1. Sanitisation: input_string.toLowerCase().trim();
2. Gateway Interception: if (input_string === "a person who") { initializeHiddenEngine(); }
3. Wheel 1 Execution: Query matching root terms in suffix database table. If terms are found, generate the word array. Run standard filter: if (definition === null || definition === "") { omitWord(); } to prevent blanks from returning to the UI canvas.
4. Wheel 2 Execution: Append non-suffix human condition synonyms and secondary classification terms be
