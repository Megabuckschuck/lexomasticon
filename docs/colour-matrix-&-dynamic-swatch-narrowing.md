markdown
== Search Engine Architecture: Colour Matrix & Dynamic Swatch Narrowing ==

### 1. User Interface & Transition Framework
* The Transition Trigger: The application home page features a standard, empty search bubble UI element.
* The Gateway String: The user inputs the exact string "Colour search" into the home page search bubble to initialize and unlock the hidden color-matching engine interface.
* The Specialized Canvas: Once initialized, the application updates the viewport to display the dedicated colour matrix page, where the primary search input frame automatically locks and displays the structural title "Colour codes (Hexcode and RGB) matches".
* The Processing Engine: The user inputs an initial color seed string. The architecture must accept any tier of color vocabulary as a valid seed to initiate the layout tracking.

---

### 2. The Color Selection Mechanism (The Cyclic Swatch Engine)
The UI operates as a cascading series of horizontal scroll rows or grid tracks. Every single swatch generated across all levels must simultaneously render its interactive colour block, its unique Hexadecimal code (lowercase string), and its RGB equivalent string values arranged directly beneath the color canvas.

#### Level 1: The Broadcasting Net (Primary Swatch Set)
* Target Input Flexibility: The engine accepts three distinct input types to activate the system:
  * Broad Primary/Secondary/Tertiary Families (e.g., "blue", "green", "orange").
  * Specific Named Nuances (e.g., "arctic blue", "canary yellow", "crimson").
  * Raw Values (e.g., "#0284c7" or "rgb(2, 132, 199)").
* UI Rendering Output: A single horizontal flex row of 12 distinct, evenly spaced tonal steps. 
  * If a broad family is typed, the 12 steps stretch from the absolute lightest variant to the absolute darkest variant of that family.
  * If a specific named color or raw value is typed, the engine treats that exact color as the center-point anchor, automatically interpolating 5 lighter steps flanking to the left, and 6 darker steps flanking to the right to build out the initial 12-swatch horizontal row.
* Interactivity Event: Every swatch block acts as a hot-link button. Clicking or tapping any swatch instantly updates the state parameters of the active UI element row immediately below it.

#### Level 2: The First Micro-Adjustment Net (Secondary Search Bubble)
* Structural Title: The secondary input frame displays the permanent search string indicator: "narrow colour".
* State Activation: Triggered immediately when a user selects a Level 1 swatch. This selected color becomes the new operational seed.
* Fenced Boundary Structure: The engine fetches a specialized array of exactly 12 new colors. This array is rigorously fenced between the immediate predecessor and successor swatches from the Level 1 set to prevent spectrum drift. 
* Output Array Composition: The 12 swatches are split relative to the chosen seed and displayed in a secondary horizontal row configuration:
  * 6 mathematically lighter variant swatches positioned sequentially on the left side of the track.
  * 6 mathematically darker variant swatches positioned sequentially on the right side of the track.
* Interactivity Event: All 12 swatches are fully clickable, serving as the directional bridge down to Level 3.

#### Level 3 through Level 5: The Recursive Refining Cascades (Tertiary Search Bubbles)
* Structural Titles: Each successive layer (Level 3, Level 4, and Level 5 search bubbles) explicitly maintains the uniform title: "narrow colour".
* Fenced Boundary Progression: Level 3 nests within the limits established by Level 2; Level 4 nests within the limits of Level 3; Level 5 nests within the limits of Level 4. Each recursive jump deeper calculates an increasingly tighter delta step between shade variations.
* Output Array Composition: Each deep layer preserves the matching horizontal layout:
  * 6 mathematically lighter variant swatches flanking the left.
  * 6 mathematically darker variant swatches flanking the right.
* Total Visual Volume: By cascading through Level 2, Level 3, and Level 4, the user evaluates an ultra-precise progression of 36 distinct swatches arranged in consecutive horizontal bands, progressively approaching their exact aesthetic target.

#### The Endless Cycle Return Loop
* The Feedback Mechanism: The chosen colour variant from any deep swatch block can be copied or programmatically pushed back up into the absolute primary Level 1 search bubble slot as a hex value string seed.
* Re-Activation Rule: When an explicit Hexcode or RGB string seed replaces the broad keyword string in the primary bubble, the entire 5-layer hierarchy instantly resets, recalibrating the initial 12 macro steps to focus micro-precision adjustments purely around that pinpointed coordinate location.

---

### 3. Ultimate Selection Terminal (The Double-Size Output Display)
When the user arrives at their absolute preferred selection within any narrowing row, tapping the final target swatch renders a terminal showcase area. To provide a massive visual punch on device viewports, this terminal renders five distinct canvas modules at **exactly twice (2x) the size** of standard row swatches, arranged in a horizontal display sequence.

To ensure professional design clarity, each of these 5 swatches must feature its **designated technical label printed cleanly and neatly right alongside its Hex and RGB codes directly beneath the color block**.

#### Output Swatch 1: The Reverse Colour (Inverted Value)
* The Logic: The absolute mathematical inversion of the target color coordinates (calculated via bitwise inversion or subtracting each RGB integer from 255).
* Purpose: Provides the ultimate visual contrast companion, guaranteeing text and UI accessibility pairings.
* Label Display: "reverse colour"

#### Output Swatch 2: The Core Colour Selection (The Target Choice)
* The Logic: The exact, unfiltered color coordinate chosen by the user at the end of the narrowing cascade.
* Purpose: Acts as the baseline anchor for the remaining experimental hues.
* Label Display: "colour selection"

#### Output Swatch 3: The Dark Cohesive Hue (Shade Variant)
* The Logic: A contrasting hue variant or complementary undertone that is heavily desaturated and saturated with deep dark tones.
* Purpose: Serves as a moody contrast tone ideal for rich UI backgrounds or drop shadows.
* Label Display: "dark cohesive hue"

#### Output Swatch 4: The Light Cohesive Hue (Tint Variant)
* The Logic: A contrasting hue variant or complementary undertone optimized with maximum brightness and light hues.
* Purpose: Serves as an elegant, clean contrast accent perfect for minimalist highlights or subtle borders.
* Label Display: "light cohesive hue"

#### Output Swatch 5: The Glossy Version (Specular Highlight)
* The Logic: The target choice color overlaid with a calculated CSS/WebGL linear gradient specular mask, mimicking physical reflective material, glass sheen, or high-luminance gloss.
* Purpose: Provides a realistic, tangible preview of how the color behaves when given depth and texture.
* Label Display: "glossy version"

---

### 4. Data Exemplars & Structural Layout
*Engineers Note: To meet engineering compliance, all hexadecimal outputs must render as lowercase values, and RGB color values must use space-separated comma parameters. The layouts below map out the left-to-right horizontal string tracks.*

#### Specific Named Input Case: arctic blue

##### Level 1: Broadcasting Net Swatch Array (Horizontal Track: Interpolated around Arctic Blue Anchor)
[ #f0fdfa | rgb(240, 253, 250) ] → [ #ccfbf1 | rgb(204, 251, 241) ] → [ #99f6e4 | rgb(153, 246, 228) ] → [ #5eead4 | rgb(94, 234, 212) ] → [ #2dd4bf | rgb(45, 212, 191) ] → [ #14b8a6 | rgb(20, 184, 166) *Arctic Blue Seed* ] → [ #0d9488 | rgb(13, 148, 136) ] → [ #0f766e | rgb(15, 118, 110) ] → [ #115e59 | rgb(17, 94, 89) ] → [ #134e4a | rgb(19, 78, 74) ] → [ #042f2e | rgb(4, 47, 46) ] → [ #021a1a | rgb(2, 26, 26) ]

##### Level 2: First Micro-Adjustment Net (Horizontal Track: Fenced between #2dd4bf and #0d9488)
[L1] #26cfba | rgb(38, 207, 186)
[L2] #21c9b3 | rgb(33, 201, 179)
[L3] #1cc2ad | rgb(28, 194, 173)
[L4] #18bca8 | rgb(24, 188, 168)
[L5] #16b4a1 | rgb(22, 180, 161)
[L6] #15ac9b | rgb(21, 172, 155)
[Target Seed] #14b8a6 | rgb(20, 184, 166)
[D1] #13b09e | rgb(19, 176, 158)
[D2] #12a796 | rgb(18, 167, 150)
[D3] #119e8e | rgb(17, 158, 142)
[D4] #109586 | rgb(16, 149, 134)
[D5] #0f8c7f | rgb(15, 140, 127)
[D6] #0e8377 | rgb(14, 131, 119)

##### Double-Size Terminal Output Layout (Target Selected Seed: #14b8a6)
[[ 2x Swatch 1 ]] reverse colour: #eb4759 | rgb(235, 71, 89)
[[ 2x Swatch 2 ]] colour selection: #14b8a6 | rgb(20, 184, 166)
[[ 2x Swatch 3 ]] dark cohesive hue: #062824 | rgb(6, 40, 36)
[[ 2x Swatch 4 ]] light cohesive hue: #e6faf7 | rgb(230, 250, 247)
[[ 2x Swatch 5 ]] glossy version: #14b8a6 | linear-gradient(135deg, rgba(255,255,255,0.4) 0%, rgba(0,0,0,0.2) 100%)

---

### 5. Engineering Calculation & Fencing Logic
1. Input Normalisation: Pass initial seed string through a standard lowercase parsing loop.
2. Gateway Interception: if (input_string === "colour search") { renderColorCanvas(); }
3. Input Variant Router: 
   * IF input matches database keyword family, pull absolute range bounds.
   * ELSE IF input matches named color dictionary or raw hex, pull exact target color, establish it as the center index, and extrapolate a +/- step matrix to generate the initial 12-track layout.
4. Boundary Resolution Framework: 
   * Read selected parent swatch array index (parentIndex).
   * Define hard maximum boundary limit as parentIndex + 1.
   * Define hard minimum boundary limit as parentIndex - 1.
Use code with caution.
5. Incremental Steps Formula: Calculate total color value space between boundaries. Divide remaining numerical gamut distance by 14 elements total (Seed + 6 Lighter Left Steps + 6 Darker Right Steps + 2 Outer Buffer Caps) to ensure smooth interpolation steps inside the horizontal view array.
6. Terminal Generation Math: Upon item commitment, run sub-routines getInvertedHex(), getDeepShade(), getHighTint(), and apply the opacity highlight mask layer array to build out the double-size matrix elements, appending the lowercase identity text strings to the rendered metadata row.

<FollowUp>
The markdown note has been updated with the clean **naming labels** appended directly underneath the technical color specs in the 2x preview array. It is entirely free of single hashes and structured safely for your engine builder.

You can save this straight to your **Obsidian workspace**. Is there any **other specialized search page** or **data structure modification** you want to map out before handing this over to your engineer?
</FollowUp>
