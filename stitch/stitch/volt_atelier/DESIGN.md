# Design System Strategy: Editorial Sonic Excellence

## 1. Overview & Creative North Star
**Creative North Star: "The Sonic Curator"**

This design system is a transition from a standard music interface to a high-end editorial experience. It is designed to feel like a premium printed monograph—intentional, compact, and authoritative. By moving away from "templated" grids, we embrace a **Dynamic Asymmetry** where content is permitted to breathe, overlap, and shift off-center. The goal is to make every screen feel handcrafted, using depth and sophisticated typography to guide the user through a curated auditory journey.

## 2. Colors
The palette is rooted in deep obsidian tones, punctuated by a singular, high-voltage accent. The system is currently operating in a **light color mode**, which allows the vibrant accent to truly pop against a brighter backdrop, creating a unique, energetic contrast while maintaining sophistication.

*   **Core Tones:** The `background` (#131313) provides a void-like canvas. Use `surface-container` tiers (Lowest to Highest) to define logical zones without relying on traditional structural lines.
*   **The "No-Line" Rule:** Explicitly prohibit 1px solid borders for sectioning. Boundaries must be defined solely through background color shifts. For example, a `surface-container-low` section sitting on a `surface` background creates a natural, soft edge.
*   **Surface Hierarchy & Nesting:** Treat the UI as physical layers. An inner card (`surface-container-highest`) should sit inside a container (`surface-container-low`), creating "nested" depth that feels like stacked sheets of fine, dark paper.
*   **Signature Textures:** Use subtle gradients transitioning from `primary` to `primary-container` for hero CTAs.
*   **The Neon Intent:** The #E6FF55 neon yellow (`primary-container`) must be used with extreme restraint. It is reserved for active play states, primary action buttons, and critical branding moments. If it covers more than 5% of the screen, it is likely overused.

## 3. Typography
The typography system juxtaposes the romanticism of high-contrast serifs with the functional precision of modern sans-serifs.

*   **Display & Headlines:** We utilize **Newsreader**. This high-contrast serif provides an editorial, sophisticated "magazine" feel. Use it for large titles and key category headers to establish an authoritative voice.
*   **Body & Titles:** We utilize **Manrope**. This modern, geometric sans-serif is used for all functional text. It ensures maximum legibility at smaller scales while maintaining a clean, premium aesthetic.
*   **Hierarchy as Identity:** 
    *   `display-lg` (3.5rem): Reserved for hero editorial titles.
    *   `headline-sm` (1.5rem): Used for section titles to maintain a bold, curated look.
    *   `label-md` (0.75rem): Used for metadata (durations, dates) to provide a clean, technical contrast to the serif headlines.

## 4. Elevation & Depth
In this system, depth is a feeling, not a drop-shadow effect.

*   **The Layering Principle:** Depth is achieved by stacking surface tokens. Place a `surface-container-lowest` card on a `surface-container-low` section to create a soft, natural lift.
*   **Ambient Shadows:** When a "floating" effect is required, shadows must be extra-diffused. Use large blur values (20px-40px) at low opacities (4%-8%). The shadow color should be a tinted version of `on-surface` to mimic ambient room light.
*   **The "Ghost Border" Fallback:** If a border is required for accessibility, use the `outline-variant` token at 15% opacity. Never use 100% opaque borders.
*   **Glassmorphism & Depth:** For persistent floating elements (like a bottom player bar), use a semi-transparent `surface-container` with a high `backdrop-blur`. This allows album art and background colors to bleed through, integrating the UI into the content.

## 5. Components

### Buttons
*   **Primary:** High-impact. Filled with `primary-container` (#E6FF55), text in `on-primary-container`. Corner radius: `full`.
*   **Secondary/Tertiary:** Minimalist. Use `ghost` styles with Newsreader serif text or subtle `surface-variant` backgrounds.

### Cards & Lists
*   **The Rule of Space:** Forbid the use of divider lines. Separate list items using vertical white space (16px–24px) or subtle shifts between `surface-container-low` and `surface-container-high`.
*   **Editorial Layout:** Images in cards should use the `lg` (1rem) or `xl` (1.5rem) roundedness scale, often appearing asymmetrically to create a "scrapbook" editorial vibe.

### Inputs & Search
*   **Search Bar:** Use `surface-container-highest` with a `full` radius. The placeholder text should be `on-surface-variant` in Manrope.
*   **Focus States:** Indicated by a subtle `outline` glow in the neon accent, never a thick solid stroke.

### Glassmorphic Player
*   **The Floating Bar:** The main playback control should appear as a frosted glass element using `surface-bright` at 60% opacity with a 20px blur. This creates a "sonic curator" look where the interface feels like it's floating over the music.

## 6. Do’s and Don’ts

### Do:
*   **Do** use asymmetrical margins (e.g., 24px left, 48px right) for header sections to break the "template" feel.
*   **Do** lean into `Newsreader` for expressive moments like "Welcome Back" or "Featured Artist."
*   **Do** use the neon accent only for the "Source of Truth" (the current playing track or the primary CTA).

### Don’t:
*   **Don’t** use 1px solid lines to separate content. Use space or tonal shifts.
*   **Don’t** use standard "drop shadows." If it looks like a 2010 UI, it’s too heavy.
*   **Don’t** align everything to a rigid center axis. Experiment with overlapping images and text to create a handcrafted, editorial layout.
*   **Don’t** use the neon accent for non-interactive elements or large background blocks.