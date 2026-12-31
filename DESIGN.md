# EchoClass — Design System Specification (`DESIGN.md`)

> **Source of Truth:** Google Stitch project **EchoClass AR Learning App** (`projects/7579748618537093118`, `DESIGN_V2`, updated `2026-12-31T08:35:08Z`) and its attached design system asset **EchoClass — Design System** (`assets/canvas_node_node_12755361823115600664`).  
> **Scope:** Faithful extraction and engineering audit of the existing Stitch design. Nothing has been redesigned, and no implementation code has been generated.

---

## 1. Design System Overview

EchoClass is a Material 3 mobile-first visual learning app designed for engineering and diploma students to point their camera at real-world machines, circuits, and lab equipment and understand how they work.

- **Visual Direction:** Calm minimalism paired with futuristic precision — soft lavender grounds (`#F5F3FF`), crisp white cards (`#FFFFFF`), deep navy ink (`#14163A`), electric violet primary (`#6C4CF1`), and electric cyan (`#22D3EE`) strictly reserved for AI/camera highlights.
- **Target Viewport:** Mobile portrait (`390px` reference width; screen artboards range from `390×884` to `390×976`).
- **Ergonomics:** Android Material 3 conventions — `48dp` (`48px`) minimum touch target (with two noted exceptions in Section 8), 8pt spacing rhythm (`4px` micro-step), `24px` card radii, and full pill (`9999px`) controls.
- **Tailwind Config Consistency:** All **15** exported Stitch screens embed the exact same `tailwind.config` definition (`darkMode: 'class'`).

### Voice, Content & Terminology

Extracted directly from the Stitch Design System:

- **Tone:** Clear, encouraging, technically accurate, and concise — like a calm lab mentor.
- **Capitalisation:** Sentence case for headings, tabs, chips, and button labels (note: some proper nouns/titles like `"Motor Mastery Quiz"` and `"3-Phase Induction Motor"` use title case in screen copy).
- **Preferred Terminology:**
  - Use **Scan** (not *Capture* or *Snap*) — *note: Camera screen `aria-label` still says `"Capture object"`*.
  - Use **Notebook** (not *Library* or *Saved*).
  - Use **Mastery** for quiz/learning progress.
- **Action Labels:** Short verb-led phrases (`"Scan an object"`, `"View in AR"`, `"Retake photo"`, `"Revise today"`).
- **Numbers & Units:** Apply `tabular-nums` on percentages, confidence scores, quiz counters, mastery bars, streaks, and engineering specs (e.g., `96% match`, `1,440 RPM`, `415V`, `4 / 5 Correct`).

---

## 2. Color Palette

### 2.1 Brand, Accent & Gradient Tokens

| Token Name | Hex | Role & Strict Usage Rules |
|---|---|---|
| `accent` | `#22D3EE` | **Electric Cyan** — strictly for camera scan brackets, analyzing scan sweep line, active analyzing icon, AI highlight dots, and badges (`AI Lab Lens`, `AI Scanning`, `AI Answer`, `96% match`, active mic state). |
| `on-accent` | `#14163A` | Deep navy ink paired with `accent` (`#22D3EE`). **Never place white text on cyan** (`1.81:1` fail). |
| `gradient-start` | `#6C4CF1` | Start stop for primary violet-to-blue gradients. |
| `gradient-end` | `#2F6BFF` | End stop for logo marks, progress bars, and floating camera shutter FAB. |

> **Observed Gradient Inconsistency:** On **3. Home (Light)**, **3b. Home (Dark)**, and **9. Notebook**, the large gradient hero cards use `from-gradient-start to-light-primary` (`#6C4CF1` → `#6C4CF1`, visually flat) instead of `from-gradient-start to-gradient-end` (`#6C4CF1` → `#2F6BFF`), whereas the logo badges, analyzing/quiz progress bars, and floating camera FAB all use `from-gradient-start to-gradient-end`. Reconcile intentionally during implementation.

### 2.2 Semantic Status Tokens

| Token | Hex | On-Token | Hex | Usage in Screens |
|---|---|---|---|---|
| `success` | `#16A34A` | `on-success` | `#272727` | Completed analysis step, high mastery bars (`88%`, `92%`), correct quiz option border/icon, live-match status dot, Profile verified icon. |
| `warning` | `#F59E0B` | `on-warning` | `#14163A` | Safety notice banner (`6. Result`), low mastery bar (`45%` Centrifugal Pump), Profile streak icon, Offline & Low-Confidence state icons/badge (`41% match`). |
| `error` | `#DC2626` | `on-error` | `#FFFFFF` | Sign Out button (`11. Profile`), wrong quiz option border/icon, Camera Denied & AI Timeout state icons. |

*(Soft tinted fills used on status banners/circles: `bg-success/15`, `bg-warning/15`, `bg-error/10`.)*

### 2.3 Light Mode Surface & Content Tokens

| Token | Hex | Usage |
|---|---|---|
| `light-background` | `#F5F3FF` | Lavender page canvas across all light screens. |
| `light-on-background` | `#14163A` | Primary headings & body ink on canvas. |
| `light-surface` | `#FFFFFF` | Elevated cards, bottom sheets, top context bar, inputs, inactive filter chips. |
| `light-on-surface` | `#14163A` | Primary ink inside white surfaces. |
| `light-surface-container` | `#E7E0FF` | Selected explanation tab, suggestion chips, progress tracks, audio button idle state, inactive onboarding dots, Profile badge pill, quiz explanation box. |
| `light-on-surface-container` | `#14163A` | Ink on `light-surface-container`. |
| `light-surface-container-low` | `#FAF8FF` | Subtle nested blocks (form inputs, spec readout rows, formula callout, segmented-control track, secondary icon pills). |
| `light-primary` | `#6C4CF1` | Electric Violet — active buttons, selected filter chips, links, progress ring stroke, user chat bubbles, active audio button. |
| `light-on-primary` | `#FFFFFF` | Ink on `light-primary`. |
| `light-secondary` | `#14163A` | Deep Navy — floating bottom nav dock, Onboarding `Next`/`Get started`, Result `Save`, Quiz `View score summary`, Offline `Check connection`. |
| `light-on-secondary` | `#FFFFFF` | Ink on `light-secondary`. |
| `light-outline` | `#5E6282` | Muted/secondary text, helper labels, inactive tabs/icons, placeholders. |
| `light-outline-variant` | `#DDD6FE` | Subtle hairlines, form input borders, drag handle, segmented-control border, Cancel button border. |

### 2.4 Dark Mode Surface & Content Tokens

| Token | Hex | Usage |
|---|---|---|
| `dark-background` | `#0B0D24` | Deep midnight-navy canvas (never pure `#000000`). |
| `dark-on-background` | `#EEF0FF` | Primary headings & body ink on dark canvas. |
| `dark-surface` | `#161A3A` | Elevated cards, bottom sheet, floating bottom nav dock, inputs, inactive chips. |
| `dark-on-surface` | `#EEF0FF` | Primary ink on `dark-surface`. |
| `dark-surface-container` | `#1F244D` | Active tab fill, progress ring track, Quiz button fill, audio button fill. |
| `dark-on-surface-container` | `#EEF0FF` | Ink on `dark-surface-container`. |
| `dark-surface-container-low` | `#111430` | Nested stat/part rows & segmented-control track. |
| `dark-primary` | `#9B85FF` | Soft Periwinkle Violet — selected chips, active buttons, links, progress ring arc, active bottom nav item, Camera shutter fill. |
| `dark-on-primary` | `#0B0D24` | Dark ink on `dark-primary`. |
| `dark-secondary` | `#23295C` | Dark secondary button (`Save` on `6b. Result (Dark)`). |
| `dark-on-secondary` | `#EEF0FF` | Ink on `dark-secondary`. |
| `dark-outline` | `#9BA1C4` | Secondary text, inactive tabs, placeholders, inactive bottom nav items. |
| `dark-outline-variant` | `#2C3366` | Hairline borders replacing drop shadows on dark cards/sheets/dock. |

### 2.5 Third-Party Brand Colors (Single Use)

Only used inside the Google OAuth SVG icon on **2. Sign In**:
`#4285F4` (Blue), `#34A853` (Green), `#FBBC05` (Yellow), `#EA4335` (Red).

### 2.6 Elevation & Shadow Tokens (`rgba`)

Stitch expresses depth via **violet-tinted ambient shadows** in Light Mode and **tonal surface steps + `1px` `dark-outline-variant` borders** in Dark Mode:

| Shadow Use | Exact CSS Value (from Stitch HTML) |
|---|---|
| Standard card elevation | `0 10px 30px -10px rgba(108, 76, 241, 0.14)` / `0 10px 28px -10px rgba(108, 76, 241, 0.14)` |
| Auth / analysis / state card | `0 12px 32px -10px rgba(108, 76, 241, 0.14)` |
| Inactive filter chip / quiz option | `0 4px 14px -4px rgba(108, 76, 241, 0.12)` / `0 6px 18px -6px rgba(108, 76, 241, 0.12)` |
| Search bar | `0 8px 24px -8px rgba(108, 76, 241, 0.12)` |
| Primary CTA button | `0 10px 24px -8px rgba(108, 76, 241, 0.4)` |
| Secondary navy button | `0 10px 24px -8px rgba(20, 22, 58, 0.32)` |
| Floating Scan Hero / Action card | `0 16px 36px -12px rgba(108, 76, 241, 0.45)` / `0 14px 32px -10px rgba(108, 76, 241, 0.4)` |
| Floating bottom nav dock (Light) | `0 16px 36px -10px rgba(20, 22, 58, 0.4)` |
| Floating bottom nav dock (Dark) | `0 16px 36px -10px rgba(11, 13, 36, 0.75)` |
| Floating camera FAB | `0 10px 24px -4px rgba(108, 76, 241, 0.55)` |
| Hero 3D stage / Analyzing image | `0 24px 48px -16px rgba(108, 76, 241, 0.28)` / `0 18px 40px -12px rgba(108, 76, 241, 0.28)` |
| Bottom sheet top shadow | `0 -12px 36px -12px rgba(108, 76, 241, 0.12)` (Onboarding) / `rgba(20, 22, 58, 0.2)` (Result) |
| Glass camera controls | `0 8px 20px -6px rgba(20, 22, 58, 0.25)` |
| Cyan scan-line glow | `0 0 16px 4px rgba(34, 211, 238, 0.65)` |
| User chat bubble | `0 8px 20px -8px rgba(108, 76, 241, 0.35)` |

---

## 3. WCAG 2.1 Contrast Audit (Computed from Tokens)

Key foreground/background combinations computed mathematically from the exact hex palette:

| Pair | Foreground / Background | Ratio | WCAG 2.1 | Note |
|---|---|---|---|---|
| Light canvas text | `#14163A` / `#F5F3FF` | **15.88:1** | AAA | Pass |
| Light card text | `#14163A` / `#FFFFFF` | **17.42:1** | AAA | Pass |
| Light muted text on bg | `#5E6282` / `#F5F3FF` | **5.40:1** | AA | Pass |
| Light muted text on card | `#5E6282` / `#FFFFFF` | **5.92:1** | AA | Pass |
| Light muted text on low | `#5E6282` / `#FAF8FF` | **5.62:1** | AA | Pass |
| Light muted text on container | `#5E6282` / `#E7E0FF` | **4.66:1** | AA | Pass |
| Light primary button text | `#FFFFFF` / `#6C4CF1` | **5.33:1** | AA | Pass |
| Light primary text on card | `#6C4CF1` / `#FFFFFF` | **5.33:1** | AA | Pass |
| Light primary text on bg | `#6C4CF1` / `#F5F3FF` | **4.86:1** | AA | Pass |
| Light primary on container | `#6C4CF1` / `#E7E0FF` | **4.19:1** | AA-Large | ⚠️ Below `4.5:1` for small text; icon-only (`22px` audio button) passes `3:1` |
| Gradient end button text | `#FFFFFF` / `#2F6BFF` | **4.50:1** | Borderline AA | ⚠️ Borderline `4.5:1` (keep text bold/large or test exact luminance) |
| Navy button / dock | `#FFFFFF` / `#14163A` | **17.42:1** | AAA | Pass (note: inactive nav items use `/65` opacity — verify in render!) |
| Accent badge | `#14163A` / `#22D3EE` | **9.64:1** | AAA | Pass |
| White on Accent *(forbidden)* | `#FFFFFF` / `#22D3EE` | **1.81:1** | FAIL | Never use (properly avoided across all 15 screens) |
| On-success / success | `#272727` / `#16A34A` | **4.53:1** | AA | Pass |
| Success icon/text on white | `#16A34A` / `#FFFFFF` | **3.30:1** | AA-Large | Pass for icons/bars; avoid small body text in pure `#16A34A` |
| On-warning / warning | `#14163A` / `#F59E0B` | **8.11:1** | AAA | Pass |
| Warning icon/text on white | `#F59E0B` / `#FFFFFF` | **2.15:1** | **FAIL** | ⚠️ Fails `3:1` non-text contrast on Profile streak & States icons |
| Error / white | `#DC2626` / `#FFFFFF` | **4.83:1** | AA | Pass (both directions) |
| Dark canvas text | `#EEF0FF` / `#0B0D24` | **16.90:1** | AAA | Pass |
| Dark card text | `#EEF0FF` / `#161A3A` | **14.92:1** | AAA | Pass |
| Dark muted text on bg | `#9BA1C4` / `#0B0D24` | **7.55:1** | AAA | Pass |
| Dark muted text on card | `#9BA1C4` / `#161A3A` | **6.67:1** | AA | Pass |
| Dark muted text on low | `#9BA1C4` / `#111430` | **7.11:1** | AAA | Pass |
| Dark primary button text | `#0B0D24` / `#9B85FF` | **6.56:1** | AA | Pass |
| Dark primary text on card | `#9B85FF` / `#161A3A` | **5.79:1** | AA | Pass |
| Dark secondary button | `#EEF0FF` / `#23295C` | **12.02:1** | AAA | Pass |

---

## 4. Typography

- **Primary Font Family:** `Plus Jakarta Sans` (weights loaded: `400`, `600`, `700`; fallback `sans-serif`) across all 5 font roles (`display`, `headline`, `title`, `body`, `label`).
- **Icon Font:** `Material Symbols Outlined` (`wght,FILL@100..700,0..1`, `display=block`). Active bottom navigation icons apply `font-variation-settings: 'FILL' 1;`.
- **Localization Font Gap:** **11. Profile** exposes a Tamil (`தமிழ்`) language switch, so a Tamil-capable fallback font (not currently loaded in Stitch HTML) will be needed if Tamil localization is implemented.

### Type Scale (13 Tokens)

| Token | Size | Line Height | Weight | Letter Spacing | In `manifestJson`? | Primary Usage |
|---|---|---|---|---|---|---|
| `display-lg` | `36px` | `44px` | `700` | `-0.5px` | Yes | Desktop/hero display (defined, unused on 390px screens) |
| `display-lg-mobile` | `28px` | `36px` | `700` | `-0.4px` | **No** *(config & DESIGN.md only)* | Onboarding slide headlines, Sign In title, Quiz score |
| `headline-lg` | `24px` | `32px` | `700` | `-0.3px` | Yes | Home user name, Result object title, Notebook title |
| `headline-md` | `20px` | `28px` | `700` | `-0.2px` | Yes | Analyzing, Quiz title, Profile name/stats, States headings, Scan/Revise hero cards |
| `headline-sm` | `18px` | `26px` | `600` | `-0.1px` | Yes | Home `"Recent scans"`, Quiz question, 3D Viewer part title |
| `title-lg` | `16px` | `24px` | `600` | `0px` | Yes | 3D Viewer header title |
| `title-md` | `14px` | `20px` | `600` | `0px` | Yes | Card titles, quiz options, settings rows, analyzing step titles, brand label |
| `body-lg` | `16px` | `24px` | `400` | `0px` | Yes | Defined in scale (unused in current 15 screens) |
| `body-md` | `14px` | `20px` | `400` | `0px` | Yes | Onboarding/Sign In/States body, Result explanation, chat bubbles, inputs |
| `body-sm` | `12px` | `18px` | `400` | `0.1px` | Yes | Greeting, timestamps, metadata subtitles, safety/quiz explanation banners |
| `label-lg` | `14px` | `20px` | `600` | `0.1px` | Yes | Primary/secondary CTA button labels, `"Skip"`, `"Create account"` |
| `label-md` | `12px` | `16px` | `600` | `0.2px` | Yes | Filter/suggestion chips, tabs, `"See all"`, `"Not this?"`, Result footer CTAs, form labels |
| `label-sm` | `12px` | `14px` | `600` | `0.3px` | Yes | Status pills, badges, confidence chips, nav dock labels, formula block, stat labels |

---

## 5. Spacing, Shapes, Glassmorphism & Motion

### 5.1 Spacing Scale (8pt Rhythm)

| Token | Value | Usage |
|---|---|---|
| `xs` | `4px` | Tight icon-label pairs, inner control padding, micro-gaps |
| `sm` | `8px` | Chip/option/card internal gaps, tight lists |
| `md` | `16px` | Horizontal page margin, card padding, grid/section gutters |
| `lg` | `24px` | Elevated card/sheet padding, header top spacing, hero padding |
| `xl` | `32px` | Screen bottom padding (`pb-xl` inside scroll), empty/score card padding, vertical auth padding |
| `2xl` | `48px` | Minimum touch target height/width, bottom clearance for floating nav dock, input icon offset |

### 5.2 Corner Radius Scale

> **Critical Implementation Warning:** EchoClass **overrides** Tailwind's default border-radius scale! Stock Tailwind `rounded-md` = `6px` and `rounded-lg` = `8px`, whereas EchoClass maps them as follows:

| Token | EchoClass Value | Stock Tailwind | Used On |
|---|---|---|---|
| `rounded-sm` | `8px` | `2px` | Scan-frame inner bracket corners, chat bubble tail corner |
| `rounded` (`DEFAULT`) | `16px` | `4px` | Default radius alias |
| `rounded-md` | `16px` | `6px` | Card thumbnails, formula callout, scan-frame brackets (analyzing) |
| `rounded-lg` | `24px` | `8px` | **All primary cards**, stat tiles, hero cards, image stages, brand icon badge |
| `rounded-xl` | `28px` | `12px` | Bottom sheets (`rounded-t-xl` on Onboarding, Result, 3D Viewer footer) |
| `rounded-full` | `9999px` | `9999px` | Buttons, chips, tabs, inputs, badges, floating bottom nav dock, avatars, progress bars |

### 5.3 Glassmorphism Rules

Per Design System rules, `backdrop-blur-md` is **strictly restricted** to overlays on top of camera viewfinders or hero gradient/3D stages:
- **1. Onboarding:** Bottom-right object label badge (`bg-light-surface/80 backdrop-blur-md`).
- **3. Home (Light/Dark):** Circular scan-card icon well (`bg-light-surface/20` / `bg-dark-background/25 backdrop-blur-md`); dark hero badge (`bg-dark-background/60 backdrop-blur-md`).
- **4. Camera (Light/Dark):** Close, Flash, Gallery, Tips glass circles and bottom hint pill.
- **5. Analyzing:** Bottom-right `"3-Phase Motor · 96%"` pill over captured photo.
- **6. Result (Light/Dark):** Floating `Back` and `3D View` pills over captured photo.
- **10. 3D Viewer:** Tappable part label pins (`Stator`, `Rotor`, `Cooling fins`) over 3D render.

### 5.4 Motion & Micro-interactions

| Token | Duration | Delay | Timing Function | Usage |
|---|---|---|---|---|
| `state-change` | `120ms` | `0ms` | `cubic-bezier(0.2, 0, 0, 1)` | Hover/press/color/rotation transitions (`active:scale-[0.98]`) |
| `surface-enter` | `280ms` | `0ms` | `cubic-bezier(0.2, 0, 0, 1)` | Defined for sheets/modals/overlays (declared, not scripted in HTML) |
| `surface-exit` | `180ms` | `0ms` | `cubic-bezier(0.3, 0, 1, 1)` | Defined for dismissing surfaces (declared, not scripted in HTML) |
| `scanSweep` *(custom keyframe on 5. Analyzing)* | `2.6s` | `0ms` | `ease-in-out infinite` | Translates cyan scan bar vertically `-64px ↔ +64px` |

*(No `prefers-reduced-motion` rule exists in Stitch HTML; add during implementation.)*

---

## 6. Responsive Design Rules

### Observed in Stitch Export
- **`@media` queries:** `0` across all 15 screens.
- **Tailwind breakpoint prefixes (`sm:`, `md:`, `lg:`, `xl:`, `2xl:`):** `0` across all 15 screens.
- **Fixed Container Width:** Every screen centers content inside `w-full max-w-[390px] mx-auto min-h-screen`.
- **Single-Viewport Mobile Design:** All grids (`grid-cols-2` Recent Scans, `grid-cols-3` Result footer & Profile stats) assume a `~390px` portrait phone viewport.
- **Horizontal Scroll Containers:** Category filter chip rows (`Home`, `Notebook`), explanation tab strip (`Result`), suggestion chip row (`Ask AI`), and state switcher (`States`) use `overflow-x-auto` with `shrink-0` items.

### Responsive Risks & Rules to Preserve/Fix in Build
1. **Bottom Navigation Dock Overflow:** Currently hardcoded to **`w-[358px]`** (`390 - 2×16px`), which overflows on `320px–360px` Android screens. Should adapt fluidly as `calc(100% - 32px)` capped at `max-w-[358px]` while keeping the exact appearance at `390px`.
2. **Safe Areas & System Bars:** No `env(safe-area-inset-top)` or `env(safe-area-inset-bottom)` insets exist; required for real Android status bar, punch-hole cameras, and gesture navigation bars.
3. **Soft Keyboard Handling:** `7. Ask AI` composer and `2. Sign In` form need `100dvh` / keyboard-inset handling so the composer stays visible.
4. **Long Copy & Narrow Widths:** `grid-cols-3` Profile stats & Result footer (`Ask`, `Quiz`, `Save`) should be checked with Tamil (`தமிழ்`) translated strings, which are typically wider than English.
5. **Tablet / Landscape / Desktop:** **Not designed in Stitch.** Do not fabricate desktop layouts without design approval; for now, treat EchoClass strictly as a portrait mobile app (optionally letterboxed/centered at `390px–430px` if previewed on web).

---

## 7. Dark Mode Coverage & Light/Dark Parity Audit

Only **3 of 12** core screens have dark-mode mockups (`3b. Home (Dark)`, `4b. Camera (Dark)`, `6b. Result (Dark)`). The other **9 screens** (`Onboarding`, `Sign In`, `Analyzing`, `Ask AI`, `Quiz`, `Notebook`, `3D Viewer`, `Profile`, `States`) have **Light Mode only**.

### Verified Parity Differences

| Pair | Difference Observed |
|---|---|
| **3. Home (Light) vs 3b. Home (Dark)** | - Hero badge: Light uses solid white pill; Dark uses translucent glass (`bg-dark-background/60 backdrop-blur-md`).<br>- Cards: Light uses violet shadows; Dark uses `border-dark-outline-variant` with zero shadows.<br>- Nav dock: Light is navy pill (`#14163A`) with white active icon; Dark is `dark-surface` (`#161A3A`) bordered pill with `#9B85FF` active icon.<br>- Dark drops `data-component-id` on the 4 recent-scan cards and introduces undeclared `-dark` chip IDs. |
| **4. Camera (Light) vs 4b. Camera (Dark)** | - Shutter inner button: Light uses `gradient-start → gradient-end`; Dark uses flat `dark-primary` (`#9B85FF`) with `#0B0D24` icon.<br>- Viewfinder scrim: Light `bg-light-secondary/20`; Dark `bg-dark-background/35`.<br>- Glass controls: Dark adds `border-dark-outline-variant`. |
| **6. Result (Light) vs 6b. Result (Dark)** | - **Missing on Dark:** `Electrical` subject category pill next to `96% match`.<br>- **Missing on Dark:** `toggleAudio()` handler, `aria-pressed`, and active color toggle on the Read Aloud button.<br>- **Missing on Dark:** `aria-pressed` updates in `setLevel()`.<br>- **Missing on Dark:** Item #2 (`Squirrel-Cage Rotor`) inside the `Parts` tab (Light shows 2 parts; Dark shows 1).<br>- Slightly shortened copy on Dark in `Uses` and `Safety` tabs.<br>- Light sheet uses top drop shadow; Dark uses `border-t border-dark-outline-variant`. |

---

## 8. Design System Drift & Accessibility Findings

### Drift Between `DESIGN.md` (Stitch), `manifestJson`, and Screen HTML
- **Undocumented Manifest IDs:** Stitch's `DESIGN.md` prose names `chip-action`, `chip-input`, `chip-with-icon`, `tabs-with-icon`, and `card-interactive-2`, none of which exist in `manifestJson` (which instead has `chip-filter-selected`, `chip-filter-default`, `chip-suggestion`, `tabs-horizontal`, `card-interactive`, `card-elevated`, `card-action`, `button-primary`, `button-secondary-dark`, `button-icon`, `button-with-icon`, `typography-display`, `typography-body`, `typography-label`).
- **Undeclared Dark IDs in Screens:** `chip-filter-selected-dark`, `chip-filter-default-dark`, and `tabs-horizontal-dark` appear in HTML but not in `manifestJson`.
- **Missing Type Token in Manifest:** `display-lg-mobile` is in `tailwind.config` and `DESIGN.md` prose, but omitted from `manifestJson.tokens.type`.

### Accessibility & Touch-Target Deviations
- **Onboarding page dots (`1. Onboarding`):** `dot-0..2` are `8px` tall (`h-2 w-6` / `h-2 w-2`), below the `48dp` minimum touch target (wrap in `48px` tap target pads visually keeping dot size identical).
- **Sign In `"Forgot?"` link (`2. Sign In`):** Lacks `min-h-[48px]`.
- **Result Audio Button (`6. Result (Dark)`):** Missing `aria-pressed` state wiring.
- **Warning Icons on White:** `#F59E0B` on `#FFFFFF` is `2.15:1` (below WCAG `3:1`).
- **Heading/SVG semantics:** `10. 3D Viewer` header uses `<span>` for the decorative `3d_rotation` circle (no `aria-hidden` on outer, fine if decorative).
- **Google Sign-In SVG (`2. Sign In`):** Properly marked `aria-hidden="true"`.

---

## 9. Embedded Asset Inventory

All raster images are currently **inlined as base64 JPEGs** directly in each Stitch HTML file (making individual screens up to **4.8 MB**!). Source references preserved via `data-stitch-original-src`:

| Asset Source Path | MIME | Approx. Size | Used In (Screens) |
|---|---|---|---|
| `../../images/motor_3d_lavender.jpg` | `image/jpeg` | ~534 KB | `01_onboarding`, `10_3d_viewer` |
| `../../images/student_avatar.jpg` | `image/jpeg` | ~709 KB | `03_home_light`, `03b_home_dark`, `11_profile` |
| `../../images/motor_lab_photo.jpg` | `image/jpeg` | ~761 KB | `03_home_light`, `03b_home_dark`, `04_camera_light`, `04b_camera_dark`, `05_analyzing`, `06_result_light`, `06b_result_dark`, `07_ask_ai`, `09_notebook` |
| `../../images/arduino_photo.jpg` | `image/jpeg` | ~664 KB | `03_home_light`, `03b_home_dark`, `09_notebook` |
| `../../images/centrifugal_pump_photo.jpg` | `image/jpeg` | ~701 KB | `03_home_light`, `03b_home_dark`, `09_notebook` |
| `../../images/oscilloscope_photo.jpg` | `image/jpeg` | ~683 KB | `03_home_light`, `03b_home_dark`, `09_notebook` |

*(Plus 1 project-level thumbnail PNG in Stitch: `projects/7579748618537093118/files/5118370394871203807`, `780×1386`. Per-screen PNG screenshots are not exposed in `DESIGN_V2` via `stitch` MCP.)*
