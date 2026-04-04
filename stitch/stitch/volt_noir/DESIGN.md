# Design System Specification

## 1. Overview & Creative North Star: The Sonic Curator

This design system is built to transform a standard utility into a high-end editorial experience. The **Creative North Star** is "The Sonic Curator"—a philosophy that treats digital music not as a database, but as a premium physical gallery. 

Unlike generic apps that rely on rigid grids and thin lines, this system utilizes **intentional asymmetry**, **extreme corner radii**, and **atmospheric depth** to create a sense of bespoke craftsmanship. We move away from the "template" look by using bold typography scales and overlapping elements that feel layered rather than flat. Every screen should feel like a custom-designed magazine cover for the user’s ears.

---

## 2. Colors

The color palette is anchored in high-contrast "Electric Yellow" set against a sophisticated, multi-tonal dark environment.

### The "No-Line" Rule
To maintain a high-end feel, **1px solid borders for sectioning are strictly prohibited.** Boundaries must be defined solely through background color shifts. For example, a `surface-container-low` (#131313) section sitting on a `background` (#0e0e0e) provides enough visual distinction without the "cheapness" of a stroke.

### Surface Hierarchy & Nesting
Depth is achieved through the intentional nesting of surface tiers. 
- **Base Level:** `surface` (#0e0e0e) or `surface-dim`.
- **Secondary Level:** `surface-container` (#1a1919) for main content blocks.
- **Tertiary Level:** `surface-container-high` (#201f1f) for cards or interactive elements within blocks.
- **Floating Level:** `surface-container-highest` (#262626) for elements requiring immediate attention.

### The "Glass & Gradient" Rule
Standard flat colors are insufficient for a premium experience.
- **Glassmorphism:** Use `surface-variant` (#262626) at 40-60% opacity with a `backdrop-blur` of 20px–40px for navigation bars and overlays.
- **Signature Gradients:** For primary CTAs, use a subtle linear gradient transitioning from `primary` (#e4fd53) to `primary-container` (#aac10f) at a 135-degree angle. This adds "soul" and prevents the Electric Yellow from feeling overly "neon-flat."

---

## 3. Typography

The typography strategy uses a "Dual-Font Editorial" approach, pairing the expressive **Plus Jakarta Sans** for displays with the hyper-functional **Inter** for UI metadata.

- **Display & Headlines (Plus Jakarta Sans):** These are the "hooks." Use `display-lg` (3.5rem) for hero titles. The tight letter spacing and bold weight create a commanding presence.
- **Titles & Labels (Inter):** These are the "navigators." Use `title-md` for track names and `label-sm` for technical metadata (e.g., bitrates, durations).
- **Visual Hierarchy:** Maintain a massive scale contrast. A `display-sm` headline next to a `label-md` metadata string creates an intentional, high-fashion asymmetry that feels expensive.

---

## 4. Elevation & Depth

We avoid traditional material shadows in favor of **Tonal Layering** and **Atmospheric Blurs.**

### The Layering Principle
Instead of a shadow, place a `surface-container-lowest` card on a `surface-container-low` section. The subtle shift from #000000 to #131313 creates a "soft lift" that feels architectural rather than digital.

### Ambient Shadows
When a floating effect is non-negotiable (e.g., a Play button on top of album art), use:
- **Blur:** 40px - 60px.
- **Opacity:** 8% - 12%.
- **Color:** Use a tinted version of `on-surface` or `primary` rather than pure black to mimic real-world light bounce.

### The "Ghost Border" Fallback
If accessibility demands a container edge, use the **Ghost Border**: the `outline-variant` (#484847) at **15% opacity**. It should be felt, not seen.

---

## 5. Components

### Buttons
- **Primary:** `primary` background, `on-primary` text. Uses `full` (9999px) roundedness. No shadow; use the Electric Yellow's inherent luminance to draw the eye.
- **Glass Secondary:** A `surface-variant` background at 20% opacity with a heavy backdrop blur. This allows the album art to peek through the button.

### Cards & Lists
- **The "No Divider" Mandate:** Dividers are forbidden. Separate list items using 12px–16px of vertical white space or a very subtle background shift on hover.
- **Corner Radii:** Use `xl` (3rem) for large container cards (like the "Now Playing" tray) and `md` (1.5rem) for individual track thumbnails.

### Player Controls
- **The Waveform:** Instead of a thin seek bar, use a variable-height waveform utilizing the `primary` color. 
- **Glass Overlays:** The player control grouping should sit on a "frosted glass" island using `surface-variant` with a blur effect, making it feel like it's floating over the music.

### Input Fields
- **Search:** Use `surface-container-highest` with `full` roundedness. The search icon should be `on-surface-variant` at 50% opacity. Avoid a bounding box; use a tonal shift against the background.

---

## 6. Do's and Don'ts

### Do:
- **Embrace Asymmetry:** Let album art bleed off one edge of the screen or overlap a header.
- **Use Massive Radii:** If in doubt, go rounder. The `xl` (3rem) radius is the signature of this design system.
- **Layer with Intent:** Ensure that "Glass" elements only appear over rich visual content (like artist photos) to maximize the blur effect.

### Don't:
- **Don't use #000000 for everything:** Use the `surface` scale to create depth. Pure black should be reserved for the deepest background layer or high-contrast text.
- **Don't use 1px lines:** Do not use lines to separate "Header," "Body," and "Footer." Use space and color.
- **Don't clutter the UI:** Premium means "selective." If a piece of metadata isn't vital, hide it or reduce its opacity using `on-surface-variant`.
- **Don't use standard easing:** Use custom cubic-beziers (e.g., `[0.22, 1, 0.36, 1]`) for transitions to make the "Glass" elements feel heavy and expensive when they slide into view.