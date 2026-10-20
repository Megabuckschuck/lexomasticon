markdown
### LEXOMASTICON DEVELOPMENT BRIEF: MILESTONE 3 (BUILD 3)
To: Arslan
From: Framework Governance Console
Status: APPROVED / PRODUCTION GREEN-LIGHT

Excellent work on the Milestone 2 TestFlight build. The definition parsing engines are highly responsive. For Build 3, we are gently re-navigating the presentation layer to transition from a rigid linear layout to a fluid, high-contrast workspace optimized for the 11-inch iPad.

#### 1. TYPOGRAPHY & VISUAL PHYSICS (SUNLIGHT OPTIMIZED)
*   Canvas: Enforce a strict Pure Digital Black (#000000) OLED background layer to minimize glare.
*   Word Identity Sovereign: The searched keyword must anchor the absolute top of the viewport. Render it in standard lowercase, hardcoded in a highly saturated, high-contrast Pure Crimson Bold font (e.g., #FF3B30). 
*   Casing Invariant: Suppress all automated mobile auto-capitalisation filters on standard vocabulary. Words must render naturally lowercase (e.g., "truth", "self") unless they are explicit proper nouns ("Gerard"). The 100% uppercase "LEXOMASTICON" variant is strictly locked to the top Title Banner asset only.

#### 2. DYNAMIC STATE TOGGLING (THE 4-LEVEL SELECTOR)
*   Interface: Implement 4 discrete UI toggle blocks occupying distinct screen space: [Simple] [Standard] [Advanced] [LEXOMASTICON].
*   Default State: "Standard" is the immutable default pipeline.
*   Hot-Swapping: Tapping between these levels must instantly re-render the definition text block underneath. Crucially, changing the level must NEVER clear or zero-out the active string in the input field. 

#### 3. THE GENERATIONAL HYPER-LINKAGE WEB
*   Deprecation: Deprecate the rigid, unweighted "Related Entries" rectangular text block entirely.
*   Fluid Lineage Tree: Implement a horizontal, expandable hyperlink architecture below the definition. Core words must link dynamically to their linguistic family lines:
    *   Immediate Generation: Siblings/Sisters (Directly connected terms).
    *   Extended Generation: Cousins/Grandparents (Secondary/Tertiary relational branches).
*   Non-Zeroing Expansion: Tapping a relative word hyperlink must dynamically expand the visual web on-screen rather than flushing the viewport text.

#### 4. PATHWAY TRAVERSAL SAFETY ANCHORS
To prevent swift orientation drift during deep ancestral word exploration, embed two sticky navigation controls at the viewport base:
*   [🏠 Return to Root]: A dynamic breadcrumb action button that instantly snaps the interface back to the original seed keyword (the origin word of the session).
*   [🏠 Console Home]: A centered static home asset that purges active memory buffers and returns the user to a pristine, clear input screen.
