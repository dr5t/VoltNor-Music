<div align="center">
  <h1>Product Design Document (PDD)</h1>
  <p><b>Volt Atelier Music Application</b></p>
</div>

---

## 1. Design Philosophy
The **Volt Atelier** design system is rooted in high aesthetics, modernity, and premium visual fidelity. Rather than using standard Material Design or flat interfaces, Volt Atelier embraces **Glassmorphism**, heavy blurring, ambient glows, and sharp typography. Keep it elegant, editorial, and deeply atmospheric.

## 2. Branding Guidelines

### Color Palette
- **Backgrounds:** Deep dark tones, almost black or very dark desaturated olive/emerald to serve as the canvas. 
- **Surfaces:** Semi-transparent white or gray overlays (glass) with high background blurs (`ImageFilter.blur(sigmaX: 20, sigmaY: 20)`).
- **Primary Accent:** `VoltAtelierColors.primaryContainer` (e.g., `#E6FF55` - High visibility neon yellow/green) used for the main call to actions, active states, and focus states. This contrasting pop brings the modern edge to the design.
- **Typography Output:** White (`#FFFFFF`) or slightly transparent white for high contrast readable text.

### Typography Hierarchy
We utilize a starkly contrasting typographic pair:
1. **Newsreader** (Serif): Used exclusively for large Display Headers, Brand Titles, and stylized Call-To-Action buttons, rendered often in *Italics* to convey an editorial, sophisticated, and artistic feeling.
2. **Manrope** (Sans-Serif): Used for all body copy, UI interactions, metadata, and form inputs for high legibility at smaller scales.

*Examples:*
- App Title / Hero Header: `Newsreader, 48pt`
- Playlist Title: `Newsreader, 32pt, Italic`
- Song Title: `Manrope, 16pt, Bold`
- Artist Name: `Manrope, 14pt, Regular`
- Labels / Caption: `Manrope, 10pt, Bold, UpperCase, Wide Tracking`

## 3. UI Component System

### 3.1. Glass Containers (`GlassContainer`)
The fundamental building block for surfaces across the app. Used for forms, mini-players, and cards.
- **Visuals:** High background blur, white translucency (`Colors.white.withValues(alpha: 0.1)`), a 1px solid white border at very low opacity to simulate a glass edge.
- **Shadows:** Minimal, soft drop shadows where necessary, but relying mostly on the blur mechanics for depth.

### 3.2. Form Inputs
- **Style:** Underline or thin outlined borders mimicking the glass aesthetic. 
- **Focus:** On focus, the bottom border highlights in the Primary Accent color.

### 3.3. Buttons
- **Primary Button:** High visibility. Colored entirely with the Primary Accent (`#E6FF55`). Text uses `Newsreader` (Italic, Semi-Bold) in contrasting dark color (OnPrimary).
- **Secondary Button:** Outlined or soft glass button with white text and no fill.

## 4. Key User Flows & Screens

### 4.1. Onboarding / Auth (`login_screen.dart`, `signup_screen.dart`)
A highly immersive full-screen background image or ambient color gradient. A heavily blurred `GlassContainer` floats in the center with the sign-in form. Primary CTA grabs immediate attention.

### 4.2. Home / Discover (`home_screen.dart`)
- **Top:** Greeting ("Good afternoon") in `Newsreader`.
- **Carousel:** Large, visually striking album carousels with sharp corners or gentle radiuses.
- **Grids:** Quick play category cards using `surfaceContainerHigh` colors and icons (e.g., Lucide Icons).

### 4.3. The Player (`interactive_player_queue`, `mini_player`)
- **Global Mini-Player:** A persistent floating `GlassContainer` at the bottom of the screen above the navigation bar. Shows track progress, track name, and play/pause controls.
- **Full Player:** Immersive full-screen overlay. Extremely large, beautiful album art scaling. Background dynamically adapts to the blurred dominant color of the album cover.

## 5. Interaction & Motion Design
- **Transitions:** Page routing should feel seamless, utilizing fade-through and subtle scaling rather than harsh slides.
- **Micro-interactions:** Tapping "Like" triggers a soft, bouncy scale animation. The play button smoothly morphs into a pause button (`AnimatedIcon`).
- **Scroll Effects:** App bars blur dynamically as lists scroll beneath them.

---
*Document Version: 1.0.0* | *Author: UX/UI Team*
