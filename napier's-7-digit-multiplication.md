## Napier's 7-digit multiplication

noun phrase (computational algorithm & interactive walkthrough) · /ˈneɪ.pi.ərz ˈsɛv.ən ˈdɪdʒ.ɪt ˌmʌl.tɪ.plɪˈkeɪ.ʃən/ · 28 letters · History of Mathematics, Logarithmic Calculation & Interactive Practice / Multiplying Any Two 7-Digit Numbers Using One Single Addition via John Napier's 1614 Forward and Reverse Lookup Tables · Continuum Seed

### etymology
Named after Scottish mathematician **John Napier** (1550–1617), who proved in his 1614 ***Mirifici Logarithmorum Canonis Descriptio*** that because every trigonometric sine in his canon was scaled to a radius of **`R = 10⁷ = 10,000,000`** (7 digits) via **`NapLog(x) = round(10⁷ · ln(10⁷ / x))`**, the product of any two 7-digit numbers **`A`** and **`B`** satisfies the exact additive identity **`NapLog((A × B) / 10⁷) = NapLog(A) + NapLog(B)`**. Instead of performing **49 single-digit multiplications** and carrying across 14 columns by hand, any reader using the **Forward `NapLog(x)` Table** and **Reverse Lookup (`Anti-NapLog`) Table** in `[[mirifici-logarithmorum-canonis-descriptio]]` can multiply two 7-digit numbers in **three effortless steps**!

### definitions
* **Elementary Definition:** (Mathematics & Interactive Practice) A **step-by-step 1614 calculation trick invented by John Napier** that lets anyone multiply two giant **7-digit numbers** together using **just one addition**—by looking up each 7-digit number in the **Forward `NapLog` Table**, adding the two numbers together, and looking up the answer backwards in the **Reverse Lookup Table**!
* **Standard Definition:** (History of Mathematics) The logarithmic multiplication algorithm introduced by John Napier in 1614, whereby the product of two 7-digit radius-scaled numbers (`R = 10⁷`) is obtained via two forward table lookups, one integer addition, and one reverse table lookup.
* **Advanced Definition:** **Isomorphic group-operation reduction on `7`-digit fixed-point integers** (`(A × B) / 10⁷ = AntiNapLog(NapLog(A) + NapLog(B))`), transforming `O(n²)` quadratic digit-by-digit multiplication (`7 × 7 = 49` partial products) into `O(n)` linear addition (`7 + 7` single-column digit addition) bounded by two `O(1)` tabular lookups—the exact computational engine that powered **Keplerian astronomy, maritime navigation, and actuarial science** for three centuries!
* **Lexomasticon Definition:** Two open quarto pages of 7-digit Napierian tables linked by a single brass pointer and one neat line of ink addition on a seventeenth-century astronomer's desk—naming logarithmic multiplication in four historic words.

### try-it-yourself walkthrough (using the two lookup tables)
Open `[[mirifici-logarithmorum-canonis-descriptio]]` alongside this page and test Napier's method yourself on **three ready-to-solve 7-digit multiplications**:

#### Worked Example 1 (Exact Match From the Tables)
Multiply **`A = 5,236,068`** by **`B = 8,660,254`**:
1. **Forward Lookup (`Table 1: NapLog(x)`):**
   * Look up `5,236,068` → **`NapLog(5,236,068) = 6,470,141`**
   * Look up `8,660,254` → **`NapLog(8,660,254) = 1,438,410`**
2. **Perform One Single Addition:**
   * `6,470,141 + 1,438,410 = 7,908,551`
3. **Reverse Lookup (`Table 2: Anti-NapLog`):**
   * Locate `L = 7,908,551` in the Reverse Lookup Table → **`4,534,568`** (scaled by `10⁷`, giving the exact 14-digit product **`45,345,680,000,000`**, matching `5,236,068 × 8,660,254 = 45,345,678,849,872` to all 7 significant figures!).

#### Try-It-Yourself Challenge A (Trigonometric Sine Product)
Multiply **`A = 7,500,000`** by **`B = 5,000,000`**:
1. **Forward Lookup:** `NapLog(7,500,000) = 2,876,821` and `NapLog(5,000,000) = 6,931,472`.
2. **One Addition:** `2,876,821 + 6,931,472 = 9,808,293`.
3. **Reverse Lookup (`L = 9,808,293`):** Reads **`3,750,000`** (`× 10⁷ = 37,500,000,000,000` — exact!).

#### Try-It-Yourself Challenge B (Exact Square Root Product)
Multiply **`A = 7,071,068`** (`sin 45°`) by **`B = 5,000,000`** (`sin 30°`):
1. **Forward Lookup:** `NapLog(7,071,068) = 3,465,736` and `NapLog(5,000,000) = 6,931,472`.
2. **One Addition:** `3,465,736 + 6,931,472 = 10,397,208`.
3. **Reverse Lookup (`L = 10,397,208`):** Reads **`3,535,534`** (`× 10⁷ = 35,355,340,000,000` — exact!).

#### Try-It-Yourself Challenge C (Your Turn!)
Pick **`A = 8,660,254`** (`sin 60°`) and **`B = 7,071,068`** (`sin 45°`):
1. Look up both in **Table 1** (`1,438,410` and `3,465,736`).
2. Add them together (`1,438,410 + 3,465,736 = 4,904,146`).
3. Find **`4,904,146`** in **Table 2** to reveal the exact 7-digit scaled answer (**`6,123,724`**)!

### usage examples
* **Historical Usage:** Seventeenth-century astronomers and navigators used *Napier's 7-digit multiplication* daily to solve spherical triangles without drowning in multi-column hand multiplication.
* **Commercial Usage:** Mathematics museums, STEM educators, and history-of-computing exhibitions use *Napier's 7-digit multiplication* as a hands-on demonstration of how logarithms accelerated scientific discovery.
* **Academic Usage:** Computer scientists highlight the complexity drop achieved by **Napier's 7-digit multiplication**: reducing **`7 × 7 = 49` single-digit multiplications** to **`1` addition** represents an algorithmic leap from quadratic `O(n²)` effort to linear `O(n)` effort!
* **Lexomasticon Usage:** Within the continuum of your Napier suite, Napier's 7-digit multiplication sits at central fulcrum `(7)` right after **Mirifici Logarithmorum Canonis Descriptio**!

### pronunciation
* **Phonetic:** NAY-pee-uhz SEV-uhn DIJ-it mul-ti-pli-KAY-shuhn
* **IPA:** /ˈneɪ.pi.ərz ˈsɛv.ən ˈdɪdʒ.ɪt ˌmʌl.tɪ.plɪˈkeɪ.ʃən/
* **Syllables:** Na-pier's sev-en dig-it mul-ti-pli-ca-tion (11 syllables)
* **Primary Stress:** First syllable (NA), third syllable (SEV), fifth syllable (DIG), and tenth syllable (CA)

### lexical family
* **Root:** John Napier (*1614 Canon*) + *NapLog(A · B / 10⁷) = NapLog(A) + NapLog(B)* + Forward & Reverse Lookup Tables
* **Family Group:** [[logarithm]], [[mirifici-logarithmorum-canonis-descriptio]], [[antilog]], [[mantissa]], [[napiers-bones]]
* **Related Entries:** [[logarithm]], [[mirifici-logarithmorum-canonis-descriptio]], [[napiers-bones]], [[slide-rule]], [[trigonometry]]
* **Family Theme:** Multiplying any two 7-digit numbers using one single addition via John Napier's 1614 lookup tables (*Napier's 7-digit multiplication*).

### rhyming words
* **Exact Rhymes:** (multiplication) application, calculation, complication, duplication, education, explanation, simplification
* **Near Rhymes:** addition, precision, division

### synonyms
Napierian logarithmic multiplication, tabular 7-digit product reduction, addition-by-logarithm method

### antonyms
(computational contrast) long-hand partial-product multiplication, lattice multiplication

### homophones / homonyms
* **Homophones:** None
* **Homonyms:** None

### human quality mapping
* **Associated Traits:** Algorithmic Complexity Reduction, Hands-On Mathematical Verification, Tabular Lookup Mastery, Scientific Time-Saving
* **Associated Archetypes:** The Seventeenth-Century Astronomer Multiplying Sines by Addition, The Mathematics Teacher Leading a Table-Lookup Workshop, John Napier Testing His 1614 Canon

### search matches
Napier's 7-digit multiplication, multiply 7 digit numbers by addition logarithm table example

### word-game metadata
* **Scrabble Score:** 46 points (letters only: N-A-P-I-E-R-S-S-E-V-E-N-D-I-G-I-T-M-U-L-T-I-P-L-I-C-A-T-I-O-N — 31 letters with words; 28 letters + digit `7`)
* **Letter Count:** 28 (letters + digit `7`; 32 characters with apostrophe, hyphen, and spaces)
* **Unique Letters:** 15 (a, c, d, e, g, i, l, m, n, p, r, s, t, u, v)
* **Letter Breakdown:** I(6), E(3), N(3), T(3), P(2), S(2), A(2), L(2), R(1), V(1), D(1), G(1), M(1), U(1), C(1)
* **Anagrams:** None (mathematical method proper noun phrase)

<details>
<summary>Morse Code</summary>

-. .- .--. .. . .-. .----. ... / --... -....- -.. .. --. .. - / -- ..- .-.. - .. .--. .-.. .. -.-. .- - .. --- -.
</details>

<details>
<summary>Global Translations (21 Languages)</summary>

* **Spanish:** multiplicación de 7 dígitos de Napier (mediante una sola suma de logaritmos)
* **French:** multiplication à 7 chiffres de Napier (par une seule addition de logarithmes)
* **German:** Napiers 7-stellige Multiplikation (durch eine einzige Addition von Logarithmen)
* **Italian:** moltiplicazione a 7 cifre di Nepero (mediante una sola addizione di logaritmi)
* **Portuguese:** multiplicação de 7 dígitos de Napier (por uma única adição de logaritmos)
* **Dutch:** Napiers 7-cijferige vermenigvuldiging (via één enkele optelling van logaritmen)
* **Russian:** умножение семизначных чисел по Неперу (одним сложением логарифмов)
* **Japanese:** ネイピアの7桁掛け算（対数表を用いた1回の足し算による乗法）
* **Mandarin Chinese:** 纳皮尔七位数乘法（利用对数表通过一次加法完成乘法）
* **Korean:** 네이피어의 7자리 곱셈（로그표를 이용한 단 한 번의 덧셈 계산법）
* **Arabic:** ضرب الأعداد ذات السبع خانات بطريقة نابير（بجمع لوغاريتميّ واحد）
* **Hindi:** नेपियर का 7-अंकीय गुणन（लघुगणक सारणी के एक जोड़ द्वारा गुणा करने की विधि）
* **Swedish:** Napiers 7-siffriga multiplikation (genom en enda addition av logaritmer)
* **Norwegian:** Napiers 7-sifrede multiplikasjon (ved én enkelt addisjon av logaritmer)
* **Danish:** Napiers 7-cifrede multiplikation (ved én enkelt addition af logaritmer)
* **Polish:** mnożenie liczb 7-cyfrowych metodą Napiera (przez jedno dodawanie logarytmów)
* **Turkish:** Napier'in 7 basamaklı çarpması (tek bir logaritma toplamasıyla çarpma yöntemi)
* **Greek:** πολλαπλασιασμός 7 ψηφίων του Νάπιερ (με μία μόνο πρόσθεση λογαρίθμων)
* **Hebrew:** כפל בן 7 ספרות של נייפייר (באמצעות חיבור לוגריתמים יחיד)
* **Latin:** multiplicatio septem notarum Neperiana (*per unam additionem logarithmorum*)
* **Esperanto:** 7-cifera multipliko de Napier (per unu sola adicio de logaritmoj)
</details>

### lexomasticon continuum
(1) [[trigonometry]]
(2) [[logarithm]]
(4) [[mirifici-logarithmorum-canonis-descriptio]]
(5) [[isomorphism]]
(7) **Napier's 7-digit multiplication**
(8) [[antilog]]  
(10) [[mantissa]]  
(11) [[interpolation]]  
(13) [[slide-rule]]  
(15) [[astronomy]]

discovery value

High Mathematical, Pedagogical & Interactive Precision — Delivers a complete **try-it-yourself 7-digit multiplication laboratory** wired directly to the **Forward `NapLog(x)` Table** and **Reverse Lookup (`Anti-NapLog`) Table** in `[[mirifici-logarithmorum-canonis-descriptio]]`, locks the seed strictly at **central fulcrum `(7)`**, and uses clean single-word continuum nodes!

versioning

- **Lexomasticon Edition:** 1.4 (Streamlined Architecture)
- **Entry Status:** Unified Blueprint Seed Operational
- **Corpus Location:** N-Series
- **Revision State:** Dense Obsidian Unified Format
```


```
Napier's bones

noun phrase (historical calculating instrument — Edinburgh, 1617) · /ˈneɪ.pi.ərz bəʊnz/ · 11 letters · History of Computing, Lattice Multiplication & Mechanical Aids / A Manually Operated Set of Numbered Ivory, Bone, or Wooden Rods Invented by John Napier in 1617 for Rapid Multiplication, Division, and Square Roots · Continuum Seed

etymology

Named after Scottish mathematician **John Napier** (1550–1617), who published their design in his final treatise _**Rabdologiae, seu Numerationis per Virgulas Libri Duo**_ (_Study of Divining/Calculating Rods_, Edinburgh, **1617**, from Greek _rhábdos_ = "rod, wand" + _lógos_ = "reckoning"). Because high-grade sets were carved from **gleaming white elephant ivory or ox-bone**—resembling miniature bones engraved with diagonal lattice multiplication tables—the rods immediately became known across Europe as **Napier's bones**(_virgulae_ / _bâtons de Neper_)! Distinct from logarithms (which convert multiplication into addition), **Napier's bones** mechanize **mediaeval lattice (_gelosia_) multiplication** into physical sliding rods that read off partial products by simple diagonal addition!

definitions

- **Elementary Definition:** (Mathematics & History of Computing) A **clever 1617 pocket calculator made of 10 numbered ivory or wooden sticks**, invented by **John Napier**—by lining up the rods side by side to match any multi-digit number, you can read off times-tables and multiply or divide huge numbers just by adding the digits inside little diagonal boxes!
- **Standard Definition:** (History of Computing) A manually operated calculating device created by John Napier in 1617, consisting of a set of rectangular rods inscribed with multiplication tables and used to perform multiplication, division, and extraction of square roots.
- **Advanced Definition:** **Modular lattice-multiplication rods (_rabdologia_)** (_John Napier, Rabdologiae, Edinburgh, 1617_), comprising an index rod (`1–9`) alongside ten digit rods (`0–9`), each divided into nine squares bisected diagonally into **tens (upper-left triangle)** and **units (lower-right triangle)**—allowing an operator to assemble any `k`-digit multiplicand dynamically and extract each partial product via **adjacent diagonal carry-addition**, serving as a direct mechanical ancestor of **Wilhelm Schickard's 1623 Calculating Clock** and **Genaille–Lucas rulers**!
- **Lexomasticon Definition:** Ten engraved ivory calculating rods arranged neatly inside a fitted walnut pocket case beside a brass divider compass and a 1617 _Rabdologiae_ title page—naming John Napier's tactile calculating rods in two historic words.

usage examples

- **Historical Usage:** Introduced in Napier's 1617 _Rabdologiae_, _Napier's bones_ became an essential pocket calculating tool for merchants, surveyors, and navigators throughout the seventeenth and eighteenth centuries.
- **Commercial Usage:** Science-museum educators, tactile-mathematics teachers, and mechanical-computing collectors craft wooden and acrylic sets of _Napier's bones_ to teach place value and lattice multiplication visually.
- **Academic Usage:** Historians of computing distinguish **John Napier's two great calculating inventions**: **logarithms (1614)** use continuous algebraic tables to turn multiplication into addition, whereas **Napier's bones (1617)** use discrete physical rods to mechanize **lattice (_gelosia_) multiplication**!
- **Lexomasticon Usage:** Within the continuum of your Napier and computing-history suite, Napier's bones sits at central fulcrum `(7)` between **lattice multiplication** and **mechanical calculating machines**!

pronunciation

- **Phonetic:** NAY-pee-uhz BOHNZ
- **IPA:** /ˈneɪ.pi.ərz bəʊnz/
- **Syllables:** Na-pier's bones (3 syllables)
- **Primary Stress:** First syllable (NA) and third syllable (BONES)

lexical family

- **Root:** John Napier (_Rabdologiae_, Edinburgh, 1617) + Greek _rhábdos_ (rod) + Carved Ivory/Bone Rods
- **Family Group:** [[rabdologia]], [[logarithm]], [[abacus]], [[slide-rule]], [[calculating-clock]]
- **Related Entries:** [[logarithm]], [[mirifici-logarithmorum-canonis-descriptio]], [[napiers-7-digit-multiplication]], [[abacus]], [[slide-rule]]
- **Family Theme:** Manually operated numbered ivory or wooden rods invented by John Napier in 1617 for rapid multiplication and division (_Napier's bones_).

rhyming words

- **Exact Rhymes:** (bones) cones, drones, groans, loans, moans, owns, phones, stones, thrones, tones, zones
- **Near Rhymes:** unknowns, postpones

synonyms

Napier's rods, _virgulae_ (Latin), _bâtons de Neper_ (French), rabdological rods

antonyms

(calculating-tool contrast) continuous logarithmic slide rule, electronic microprocessor

homophones / homonyms

- **Homophones:** None
- **Homonyms:** bones (calculating rods vs. skeletal structures)

human quality mapping

- **Associated Traits:** Tactile Mechanical Ingenuity, Diagonal Place-Value Clarity, Portable Calculating Craft, Pre-Electronic Computing Heritage
- **Associated Archetypes:** John Napier Designing _Rabdologiae_ in Edinburgh (1617), The Seventeenth-Century Merchant Carrying Ivory Rods in a Pocket Case, Wilhelm Schickard Mounting Napier's Cylinders Inside His 1623 Calculating Clock

search matches

Napier's bones, John Napier 1617 Rabdologiae lattice multiplication calculating rods etymology

word-game metadata

- **Scrabble Score:** 16 points (letters only: N-A-P-I-E-R-S-B-O-N-E-S)
- **Letter Count:** 11 (letters; 13 characters with apostrophe and space)
- **Unique Letters:** 9 (a, b, e, i, n, o, p, r, s)
- **Letter Breakdown:** N(2), E(2), S(2), A(1), P(1), I(1), R(1), B(1), O(1)
- **Anagrams:** None (11-letter historical instrument proper noun)

lexomasticon continuum

(1) [[abacus]]  
(2) [[multiplication]]  
(4) [[rabdologia]]  
(5) [[logarithm]]  
(7) **Napier's bones**  
(8) [[napiers-7-digit-multiplication]]  
(10) [[slide-rule]]  
(11) [[arithmometer]]  
(13) [[computation]]  
(15) [[microprocessor]]

discovery value

High Historical, Mechanical & Etymological Precision — Unpacks **Napier's bones** (_Rabdologiae_, 1617, from Greek _rhábdos_ = "rod"), contrasts Napier's tactile lattice rods against his 1614 logarithms, locks the seed strictly at **central fulcrum `(7)`**, and uses clean single-word continuum nodes!

versioning

- **Lexomasticon Edition:** 1.4 (Streamlined Architecture)
- **Entry Status:** Unified Blueprint Seed Operational
- **Corpus Location:** N-Series
- **Revision State:** Dense Obsidian Unified Format

```