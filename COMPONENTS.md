# EchoClass — Component Inventory & Reuse Specification (`COMPONENTS.md`)

> **Source:** All 15 screens in Stitch project `projects/7579748618537093118` plus `EchoClass — Design System` (`manifestJson`).  
> This document catalogs every button, card, input, nav element, indicator, icon, and media asset observed in the design, without inventing extra components or writing implementation code.

---

## 1. Stitch Design System Manifest Audit

| Manifest `data-component-id` | Group / Variant | Used in Screens | Status |
|---|---|---|---|
| `button-primary` | Button / Primary | `02_sign_in` (1×) | Active |
| `button-secondary-dark` | Button / Primary | `01_onboarding` (1×) | Active |
| `button-with-icon` | Button / With Icon | `10_3d_viewer` (1×) | Active |
| `button-icon` | Button / Icon | *(none tagged)* | Declared in manifest, untagged equivalents used in Camera/Result/Ask AI/3D/States |
| `card-elevated` | Card / Elevated | `03_home_light` (4×) | Active *(untagged in `03b_home_dark`)* |
| `card-action` | Card / Action | `09_notebook` (1×) | Active |
| `card-interactive` | Card / Interactive | *(none tagged)* | Declared in manifest, pattern appears in `Continue learning` & `Notebook` list rows |
| `chip-filter-selected` | Chip / Filter | `03_home_light` (1×), `09_notebook` (1×) | Active |
| `chip-filter-default` | Chip / Filter | `03_home_light` (3×), `09_notebook` (3×) | Active |
| `chip-suggestion` | Chip / Suggestion | `07_ask_ai` (3×) | Active |
| `tabs-horizontal` | Tabs / Horizontal | `06_result_light` (1×) | Active |
| `typography-display` | Typography / Display | *(none tagged)* | Declared in manifest |
| `typography-body` | Typography / Body | *(none tagged)* | Declared in manifest |
| `typography-label` | Typography / Label | *(none tagged)* | Declared in manifest |
| `chip-filter-selected-dark` | *(Undeclared)* | `03b_home_dark` (1×) | Used in HTML, **missing from manifest** |
| `chip-filter-default-dark` | *(Undeclared)* | `03b_home_dark` (3×) | Used in HTML, **missing from manifest** |
| `tabs-horizontal-dark` | *(Undeclared)* | `06b_result_dark` (1×) | Used in HTML, **missing from manifest** |

*(Also note: Stitch `DESIGN.md` prose mentions `chip-action`, `chip-input`, `chip-with-icon`, `tabs-with-icon`, and `card-interactive-2`, which do **not** exist in `manifestJson`.)*

---

## 2. Reusable Components Catalog

### 2.1 Actions & Buttons

| Component | Variants Observed | Visual Spec (from Stitch) | Used In (Screens) | Notes / Props Needed |
|---|---|---|---|---|
| **Primary Pill Button** | Default, With Icon, Compact (footer) | `min-h-[48px]`, `rounded-full`, `bg-light-primary` / `dark-primary`, `label-lg`/`label-md`, primary glow shadow (light) | Sign In, Result (`Ask`), Quiz score (`Back to questions`), 3D Viewer (`View in AR`), States (`Open settings`, `Retry`, `Retake photo`, `Scan an object`) | Label, optional leading/trailing icon, disabled, loading |
| **Secondary Navy Button** | Default, With Icon | `min-h-[48px]`, `rounded-full`, `bg-light-secondary` / `dark-secondary`, navy shadow (light) | Onboarding (`Next`, `Get started`), Result (`Save`), Quiz (`View score summary`), States (`Check connection`) | Label, optional icon |
| **Surface / Tonal Button** | Container (`surface-container`), Outline (`border-outline-variant`) | `min-h-[48px]`, `rounded-full`, `#E7E0FF` or `#FFFFFF` + border | Analyzing (`Cancel`), Result (`Quiz`), Notebook (`Revise today` → `Start`) | Variant, label, optional icon |
| **Destructive Pill Button** | Solid Error | `min-h-[48px]`, `rounded-full`, `bg-error` `#DC2626`, `text-on-error` `#FFFFFF`, icon `logout` | Profile (`Sign out`) | Confirmation state (recommended gap fix) |
| **OAuth Provider Button** | Google | `min-h-[48px]`, `rounded-full`, `bg-light-surface-container-low`, `border-light-outline-variant`, inline Google SVG | Sign In (`Continue with Google`) | Provider icon, label |
| **Icon Circle Button** | Surface, Container, Glass (light/dark), Active Toggle | `48×48`, `rounded-full`, centered `20–22px` Material icon | Back (`Result`, `Ask AI`, `3D Viewer`, `States`), Close/Flash/Gallery/Tips (`Camera`), Audio Read-Aloud (`Result`), Mic/Send (`Ask AI`), Password Eye (`Sign In`), Rotate Controls (`3D Viewer`), 3D Shortcut (`Ask AI`) | `aria-label`, optional `aria-pressed` (Audio, Mic, Flash), surface mode (`solid`/`container`/`glass`) |
| **Camera Shutter Button** | Light (gradient core), Dark (`dark-primary` core) | Outer `80×80` ring (`p-xs`, white or dark surface + border), inner circle w/ `30px` `photo_camera` | Camera (Light & Dark) | Disabled (offline/denied) state |
| **Floating Camera FAB** | Nav Dock Center Action | `56×56`, `-mt-lg` raised offset, `gradient-start → gradient-end`, `4px` background cutout border, `26px` `photo_camera` | Bottom Nav Dock (`Home`, `Home Dark`, `Notebook`, `Quiz`, `Profile`) | `aria-label="Scan object"` |
| **Text Action Link** | Muted, Primary | `label-lg`/`label-md`, `min-h-[48px]` (missing on `Forgot?`) | Onboarding (`Skip`), Home (`See all`), Result (`Not this?`), Sign In (`Forgot?`, `Create account`), States (`Browse saved notebook instead`) | Ensure `48dp` hit target on `Forgot?` |
| **Quiz Option Pill** | Default, Selected-Correct, Selected-Wrong | Full-width `min-h-[56px]`, `rounded-full`, left label + right status icon (`check_circle` / `cancel`) | Quiz (`A–D` options) | Prefix (`A–D`), text, `tabular-nums`, state (`idle`/`correct`/`wrong`) |
| **3D Part Pin** | Selected (`border-primary` + cyan dot), Unselected (`border-transparent` + violet dot) | `min-h-[48px]`, `px-md`, `rounded-full`, `bg-light-surface/90..95 backdrop-blur-md`, `10px` status dot + label | 3D Viewer (`Stator`, `Rotor`, `Cooling fins`) | Label, position `(x%, y%)`, `aria-pressed` |

### 2.2 Inputs, Selection & Form Controls

| Component | Variants Observed | Visual Spec | Used In | Notes |
|---|---|---|---|---|
| **Pill Search Input** | Light & Dark | `min-h-[48px]`, `rounded-full`, leading `search` icon, `pl-2xl pr-md`, `focus:border-primary focus:ring-0` | Home (Light & Dark) | Placeholder `"Search motors, circuits, labs..."`; needs clear button & submit/filter wiring |
| **Pill Text / Email Input** | Light | `min-h-[48px]`, `rounded-full`, `bg-light-surface-container-low`, `border-light-outline-variant`, top `label-md` | Sign In (`College email`) | Needs validation & error helper text state |
| **Pill Password Input** | Light w/ Toggle | Same as Text Input + `pr-2xl` and trailing `48×48` eye toggle icon | Sign In (`Password`) | Remove pre-filled literal dot value in real app |
| **Chat Composer Bar** | Light | White `rounded-full` container (`p-xs pl-md`), flex `chat-input` + `48×48` `mic` toggle + `48×48` `send` | Ask AI | Handle empty submit, keyboard insets, voice-active feedback |
| **Segmented Control (2-up)** | Full-width, Inline compact | `p-xs rounded-full`, `surface-container-low` track (+ border on Result), active pill `bg-primary` | Result (`Beginner \| Advanced`), Profile (`English \| தமிழ்`) | Options array, active index, `aria-pressed` |
| **Filter Chip** | Selected, Default (Light & Dark) | `min-h-[48px]`, `px-md`, `rounded-full`, `shrink-0`, horizontal scroll container | Home (`Machines`, `Electronics`, `Plants`, `Science`), Notebook (`All`, `Machines`, `Electronics`, `Needs review`) | Note: standardize `"All"` across Home & Notebook |
| **Suggestion Chip** | Container | `min-h-[48px]`, `px-md`, `rounded-full`, `bg-light-surface-container`, `shrink-0` | Ask AI (3 prompt pills) | Prompt text |
| **Horizontal Tab Bar** | Explanation Tabs, State Tabs | `role="tablist"`, `overflow-x-auto`, `min-h-[48px]` pill buttons; Result uses `surface-container` active fill, States uses `primary` active fill | Result (`How it works`, `Parts`, `Uses`, `Safety`), States (5 tabs) | Reconcile active-tab token vs `manifestJson` (`bg-primary` vs `bg-surface-container`) |
| **Toggle Switch (Visual)** | Off state only | `w-12 h-7 rounded-full`, `surface-container` track, `20×20` white knob | Profile (`Dark theme`) | Missing **On** visual state & accessible `role="switch"` / `aria-checked` |
| **Onboarding Page Dots** | Active (`w-6` primary pill), Inactive (`w-2` container dot) | `h-2`, `gap-sm`, `role="tablist"` | Onboarding (3 dots) | Wrap visually small dots inside `48×48` invisible tap targets |

### 2.3 Navigation & Chrome

| Component | Structure & Dimensions | Used In | Notes |
|---|---|---|---|
| **Floating Bottom Navigation Dock** | Fixed `bottom-md`, centered, `w-[358px]` *(fix to fluid `calc(100%-32px) max-w-[358px]`)*, `rounded-full`, 5 slots (`Home`, `Notebook`, elevated center `Camera FAB`, `Quiz`, `Profile`), active icon `FILL=1` | Home (L/D), Notebook, Quiz, Profile | **Single shared shell component**; needs dark mode + safe-area bottom inset |
| **Brand Wordmark Header** | `view_in_ar` gradient icon badge (`w-8 h-8` circle or `w-12 h-12` `rounded-lg`) + `"EchoClass"` label | Onboarding, Sign In | Reusable `<BrandMark size="sm|lg" />` |
| **Sub-Screen Back Header** | Left `48×48` Back circle + centered/left title + optional right pill/icon | Result (glass overlay), Ask AI (sticky w/ thumbnail), 3D Viewer, States | Consolidate variant props (`overlay`, `sticky`, `transparent`) |
| **Camera Overlay Header / Footer** | Top: Close + Flash glass circles; Bottom: Gallery + Shutter + Tips | Camera (Light & Dark) | Transparent over viewfinder |
| **Bottom Sheet Surface** | `rounded-t-xl` (`28px`), top shadow (light) or top hairline border (dark), optional `40×4px` centered drag handle | Onboarding, Result (L/D), 3D Viewer footer | Support expand/collapse gesture on Result |

### 2.4 Cards, Containers & Feedback Banners

| Component | Layout Anatomy | Used In |
|---|---|---|
| **Scan Hero Card** | Gradient `rounded-lg p-lg`, left (`AI Lens Ready` pill, `headline-md`, `body-sm`), right `56×56` glass icon circle (`center_focus_strong`) | Home (L/D) |
| **Revise Today Action Card** | Gradient `rounded-lg p-lg`, left (`Spaced repetition`, `Revise today`, `3 items due...`), right white `Start` pill | Notebook |
| **Continue Learning Card** | Surface `rounded-lg p-md`, `56×56` SVG progress ring (`72%`), text stack, trailing `chevron_right` | Home (L/D) |
| **Recent Scan Grid Card (`card-elevated`)** | `rounded-lg p-sm`, `h-24` `rounded-md` thumbnail (`object-cover`), title + `"Category · age"` subtitle, `h-full` equal height in 2-col grid | Home (L/D) — 4× each |
| **Saved Notebook Row Card** | `rounded-lg p-md`, `64×64` `rounded-md` thumbnail, title + mastery `%` row, subtitle (`"Machines · 12 notes"`), `6px` mastery bar | Notebook — 4× |
| **Learning Stat Tile** | `rounded-lg p-md`, centered `20px` semantic icon + `headline-md tabular-nums` value + `label-sm` label (`Scans`, `Mastery`, `Streak`) | Profile — 3× in `grid-cols-3` |
| **Settings List Card** | `rounded-lg p-md`, rows (`min-h-[48px]`, leading `20px` primary icon + `title-md` label + trailing control) separated by `1px` `outline-variant/50` | Profile |
| **Auth Card** | `rounded-lg p-lg`, OAuth button + divider + form fields + primary CTA | Sign In |
| **Analysis Progress Card** | `rounded-lg p-lg`, header (`Analyzing object` + `Step 2 of 3`), `6px` linear gradient bar, 3-step vertical status list (done / active / pending) | Analyzing |
| **Info / Spec / Part Row** | `rounded-lg p-md bg-surface-container-low`, either key-value horizontal (`Rated speed` / `1,440 RPM`) or title + description vertical (`Stator Windings`) | Result (L/D) |
| **Safety Warning Banner** | `rounded-lg p-md bg-warning/15`, leading `20px` `warning` icon + `body-sm` copy | Result (L/D) `Safety` tab |
| **Quiz Explanation Banner** | `rounded-lg p-md bg-light-surface-container`, leading `20px` status icon + `body-sm` copy | Quiz *(support error variant too)* |
| **Chat Message Bubble** | **User:** right-aligned, `max-w-[82%]`, `bg-primary rounded-lg rounded-br-sm`. **AI:** left-aligned, `max-w-[88%]`, `bg-surface rounded-lg rounded-bl-sm`, `AI Answer` cyan badge + optional topic + optional `surface-container-low` formula box | Ask AI |
| **System State Card** | `rounded-lg p-xl` centered stack: `64×64` tinted circular icon + optional badge (`41% match`) + `headline-md` title + `body-md` body + primary/secondary pill CTA + optional text link | States (5×), Quiz Score Summary (reuses same anatomy!) |

### 2.5 Data Display, Overlays & Media Primitives

- **Circular Progress Ring (SVG):** `56×56`, `viewBox="0 0 56 56"`, `r=22`, `stroke-width=5`, `stroke-linecap=round`, track (`#E7E0FF` / `#1F244D`), arc (`#6C4CF1` / `#9B85FF`), rotated `-90°`, centered `label-sm tabular-nums` text. (`Home` L/D).
- **Linear Progress Bar:** `h-1.5` or `h-2` `rounded-full` track in `surface-container`; fill is gradient (`gradient-start → gradient-end`) for progress (`Analyzing`, `Quiz`) or semantic (`success` ≥80%, `primary` ~74%, `warning` <50%) for mastery (`Notebook`).
- **Status & AI Badges:** Compact `rounded-full px-sm py-xs label-sm`:
  - Cyan AI badges (`bg-accent text-on-accent`): `AI Lab Lens`, `AI Scanning`, `AI Answer`, `96% match`.
  - Neutral/glass pills: `3-Phase Induction Motor`, `AI Lens Ready` (with `8px` cyan dot), `Electrical`, `Copper · Class F`, `Diploma in Electrical Engg · Sem 4`.
  - Warning badge: `41% match` (`bg-warning/15 text-light-on-surface`).
- **Scan Frame Brackets:** 4 absolute corner `L`-shaped CSS borders in `border-accent`: compact `16×16` (`2px`) on Onboarding, `20×20` (`3px`) on Analyzing, `40×40` (`4px`) inside `256×256` on Camera.
- **Animated Scan Sweep Line:** Full-width `4px` (`h-1`) `bg-accent` line with cyan glow + `scanSweep` keyframe (`Analyzing`).
- **Avatar:** Circular `object-cover`: `48×48` with `2px` border (`Home`), `80×80` with `4px` border + `28×28` bottom-right `school` badge (`Profile`).

---

## 3. Complete Icon Inventory (43 Material Symbols Outlined)

| Category | Icons (Screen References) |
|---|---|
| **Navigation & Chrome** | `home` *(Nav)*, `book_2` *(Nav, States)*, `quiz` *(Nav, Result)*, `person` *(Nav)*, `arrow_back` *(Result, Ask AI, 3D, States)*, `arrow_forward` *(Onboarding, Quiz)*, `chevron_right` *(Home, Profile)*, `close` *(Camera, Quiz)*, `logout` *(Profile)* |
| **Camera, AR & 3D** | `photo_camera` *(Nav FAB, Camera)*, `center_focus_strong` *(Home, Profile)*, `center_focus_weak` *(States)*, `no_photography` *(States)*, `flash_off` *(Camera)*, `photo_library` *(Camera)*, `view_in_ar` *(Onboarding, Sign In, 3D)*, `3d_rotation` *(Result, Ask AI, 3D)*, `swipe` *(3D)*, `rotate_left` *(3D)*, `restart_alt` *(3D)*, `rotate_right` *(3D)* |
| **AI & Learning** | `auto_awesome` *(Onboarding, Analyzing, Result)*, `hub` *(Analyzing)*, `menu_book` *(Analyzing)*, `mic` *(Ask AI)*, `send` *(Ask AI)*, `volume_up` *(Result; JS swaps to `stop_circle`)*, `bookmark_add` *(Result)*, `emoji_events` *(Quiz score)*, `school` *(Profile)*, `verified` *(Profile)*, `local_fire_department` *(Profile)* |
| **Inputs, Settings & Feedback** | `search` *(Home)*, `visibility` *(Sign In; JS swaps to `visibility_off`)*, `translate` *(Profile)*, `dark_mode` *(Profile)*, `shield` *(Profile)*, `help_outline` *(Camera)*, `check` *(Analyzing)*, `check_circle` *(Quiz)*, `warning` *(Result)*, `wifi_off` *(States)*, `hourglass_disabled` *(States)* |

*(Note: JS-swapped icons `visibility_off`, `stop_circle`, and `cancel` are not rendered in the initial DOM but are referenced by inline scripts — include them in font subsetting/icon bundle!)*

---

## 4. Highest-Priority Reuse Matrix

Components appearing across **2+ screens** (extract these as core shared primitives when implementation is approved):

| Shared Component | Screen Count | Screens |
|---|---|---|
| **Bottom Navigation Dock** | 5 | Home (L/D), Notebook, Quiz, Profile |
| **Button (`Primary`/`Secondary`/`Tonal`/`Icon`/`Glass`)** | 15 | All screens |
| **Status / AI Highlight Badge** | 10 | Onboarding, Home (L/D), Analyzing, Result (L/D), Ask AI, 3D Viewer, Profile, States |
| **Sub-Screen Top Header** | 7 | Camera (L/D), Result (L/D), Ask AI, 3D Viewer, States |
| **Filter / Suggestion / Tab Pill Strip** | 6 | Home (L/D), Result (L/D), Ask AI, Notebook, States |
| **Scan Frame Corner Brackets** | 4 | Onboarding, Camera (L/D), Analyzing |
| **Bottom Sheet Container** | 4 | Onboarding, Result (L/D), 3D Viewer |
| **Gradient Hero Action Card** | 3 | Home (L/D), Notebook |
| **Linear Progress Bar** | 3 | Analyzing, Quiz, Notebook |
| **System / Empty / Summary State Card** | 2+ (6 uses) | States (5 variants), Quiz Score Summary |
| **Circular Progress Ring** | 2 | Home (L/D) |
| **Segmented Control (2-option)** | 3 | Result (L/D), Profile |
| **User Avatar** | 3 | Home (L/D), Profile |
| **Brand Logo Mark** | 2 | Onboarding, Sign In |
| **Scanned Object Card (Thumbnail + Meta)** | 3 | Home (L/D grid), Notebook (list w/ mastery bar) |
