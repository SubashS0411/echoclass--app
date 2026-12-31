# EchoClass — Screen Inventory & Navigation Flow (`SCREEN_FLOW.md`)

> **Source:** All 15 screens from Google Stitch project **EchoClass AR Learning App** (`projects/7579748618537093118`, `DESIGN_V2`).  
> Every link edge below is extracted verbatim from `href` attributes and inline JavaScript handlers in the exported Stitch HTML.

---

## 1. Complete Screen Inventory (15 Screens + 1 Design System)

| # | Stitch Title | Node ID | Canvas `(x, y)` | Artboard (px) | Theme | Nav Dock | Original Stitch Path | Primary Purpose |
|---|---|---|---|---|---|---|---|---|
| DS | EchoClass — Design System | `node_12755361823115600664` | `(-1506, 43)` | `960 × 1440` | Light/Dark | No | `assets/canvas_node_...` | Design tokens, `DESIGN.md`, component manifest |
| 1 | 1. Onboarding | `node_14804714031377178317` | `(420, 0)` | `390 × 884` | Light | No | `../onboarding/Onboarding.html` | 3-slide product intro with Skip / Next / Get started |
| 2 | 2. Sign In | `node_12841495444347733122` | `(910, 0)` | `390 × 884` | Light | No | `../sign-in/SignIn.html` | Google SSO & email/password login |
| 3 | 3. Home (Light) | `node_6321139318161879833` | `(1400, 0)` | `390 × 970` | Light | Yes | `../home/Home.html` | Main dashboard: search, category chips, scan hero, continue learning, recent scans |
| 4 | 4. Camera (Light) | `node_16185685675003586513` | `(1890, 0)` | `390 × 884` | Light | No | `../camera/Camera.html` | Full-screen viewfinder with cyan scan brackets, flash, gallery, shutter, tips |
| 5 | 5. Analyzing | `node_17494286539582564332` | `(2380, 0)` | `390 × 884` | Light | No | `../analyzing/Analyzing.html` | 3-step AI recognition progress over captured photo |
| 6 | 6. Result (Light) | `node_10328742760810057192` | `(2870, 0)` | `390 × 884` | Light | No | `../result/Result.html` | Identified object sheet: confidence, audio, Beginner/Advanced, 4 tabs, Ask/Quiz/Save |
| 7 | 7. Ask AI | `node_18359922666253362508` | `(3360, 0)` | `390 × 884` | Light | No | `../ask-ai/AskAi.html` | Contextual AI Lab Tutor chat tied to scanned object |
| 8 | 8. Quiz | `node_16751329030023990777` | `(0, 1170)` | `390 × 908` | Light | Yes | `../quiz/Quiz.html` | Multiple-choice mastery quiz + toggleable score summary view |
| 9 | 9. Notebook | `node_3302372123632812977` | `(490, 1170)` | `390 × 908` | Light | Yes | `../notebook/Notebook.html` | Saved scans deck, category filter, spaced-repetition card, mastery bars |
| 10 | 10. 3D Viewer | `node_11598574817944537181` | `(980, 1170)` | `390 × 884` | Light | No | `../viewer-3d/Viewer3D.html` | Interactive 3D preview with part pins, rotation controls, part detail sheet, AR trigger |
| 11 | 11. Profile | `node_8031249086204916904` | `(1470, 1170)` | `390 × 908` | Light | Yes | `../profile/Profile.html` | Student info, learning stats, Language/Dark Theme/Privacy settings, Sign out |
| 12 | 12. States | `node_5750514011894065725` | `(1960, 1170)` | `390 × 884` | Light | No | `../states/States.html` | Showcase of 5 edge/empty states switched via top tabs |
| 3b | 3b. Home (Dark) | `node_11116771129841593540` | `(2450, 1170)` | `390 × 976` | Dark | Yes | `../home-dark/HomeDark.html` | Dark theme variant of Home |
| 4b | 4b. Camera (Dark) | `node_14794474609973231342` | `(2940, 1170)` | `390 × 884` | Dark | No | `../camera-dark/CameraDark.html` | Dark theme variant of Camera |
| 6b | 6b. Result (Dark) | `node_12578821947089881994` | `(3430, 1170)` | `390 × 884` | Dark | No | `../result-dark/ResultDark.html` | Dark theme variant of Result |

---

## 2. Navigation Architecture Diagram

```mermaid
flowchart TD
    subgraph Auth["Entry & Authentication"]
        S1["1. Onboarding (3 slides)"]
        S2["2. Sign In"]
    end

    subgraph Shell["Primary App Shell (Floating Bottom Nav)"]
        S3["3. Home (Light)"]
        S9["9. Notebook"]
        S8["8. Quiz (+ Score View)"]
        S11["11. Profile"]
    end

    subgraph ScanFlow["Core Scan & Inspect Flow"]
        S4["4. Camera (Light)"]
        S5["5. Analyzing"]
        S6["6. Result (Light)"]
        S7["7. Ask AI"]
        S10["10. 3D Viewer"]
    end

    subgraph DarkFlow["Dark Theme Subset (Partial)"]
        S3b["3b. Home (Dark)"]
        S4b["4b. Camera (Dark)"]
        S6b["6b. Result (Dark)"]
    end

    S12["12. States (5 Edge/Empty States)"]

    S1 -->|"Skip / Get started"| S2
    S2 -->|"Continue with Google / Sign in"| S3
    S2 -->|"Create account (GAP)"| S1
    S2 -.->|"Forgot? (# dead link)"| S2

    S3 -->|"Avatar"| S11
    S3 -->|"Scan card / FAB"| S4
    S3 -->|"Continue / Recent scans"| S6
    S3 -->|"See all"| S9

    S4 -->|"Close"| S3
    S4 -->|"Capture"| S5
    S4 -->|"Tips (?)"| S12

    S5 -->|"Match pill (96%)"| S6
    S5 -->|"Cancel"| S4

    S6 -->|"Back"| S3
    S6 -->|"3D View"| S10
    S6 -->|"Not this?"| S12
    S6 -->|"Ask"| S7
    S6 -->|"Quiz"| S8
    S6 -->|"Save (no toast)"| S9

    S7 -->|"Back"| S6
    S7 -->|"3D Icon"| S10

    S10 -->|"Back"| S6

    S9 -->|"Revise today -> Start"| S8
    S9 -->|"Saved item card"| S6

    S11 -->|"Dark theme (one-way)"| S3b
    S11 -->|"Privacy & camera data"| S12
    S11 -->|"Sign out"| S2

    S3b -->|"Scan card / FAB"| S4b
    S3b -->|"Continue / Recent scans"| S6b
    S3b -->|"Notebook / Quiz / Profile (exits dark)"| S9
    S4b -->|"Close"| S3b
    S4b -->|"Capture (exits dark)"| S5
    S4b -->|"Tips (?)"| S12
    S6b -->|"Back"| S3b
    S6b -->|"Ask / Quiz / Save / 3D View (exits dark)"| S7

    S12 -->|"Back"| S3
    S12 -->|"Browse notebook"| S9
    S12 -->|"Retry"| S5
    S12 -->|"Retake / Scan"| S4
```

### Core Scan-to-Mastery Journey

```mermaid
sequenceDiagram
    participant U as Student
    participant H as Home
    participant C as Camera
    participant A as Analyzing
    participant R as Result
    participant T as Ask AI / 3D Viewer
    participant Q as Quiz / Notebook

    U->>H: Tap "Scan an object" or center Camera FAB
    H->>C: Open viewfinder
    U->>C: Frame object inside cyan brackets & capture
    C->>A: Pass captured photo
    Note over A: 3 steps: Identifying -> Finding parts -> Writing explanation
    A->>R: Navigate on match (currently manual pill click)
    U->>R: Toggle Beginner/Advanced, switch 4 tabs, read aloud
    opt Deep Dive
        U->>T: Tap "Ask" (AI Tutor) or "3D View" (part pins + AR CTA)
    end
    U->>Q: Tap "Quiz" to test mastery or "Save" to Notebook
```

---

## 3. Exact Edge-by-Edge Link Table

Every `<a href>` extracted from all 15 Stitch HTML files:

| Source Screen | Trigger Element | Target | Notes |
|---|---|---|---|
| **1. Onboarding** | `Skip` | `2. Sign In` | Top-right text link |
| **1. Onboarding** | `Get started` | `2. Sign In` | Visible on Slide 3 only |
| **2. Sign In** | `Continue with Google` | `3. Home (Light)` | Direct link (no OAuth flow) |
| **2. Sign In** | `Forgot?` | `#` | **Dead link** |
| **2. Sign In** | `Sign in` | `3. Home (Light)` | Link styled as button; bypasses form submit |
| **2. Sign In** | `Create account` | `1. Onboarding` | **Wrong/missing target** (no Sign Up screen) |
| **3. Home (Light)** | Profile avatar | `11. Profile` | Top-right |
| **3. Home (Light)** | `Scan an object` hero card | `4. Camera (Light)` | Large gradient card |
| **3. Home (Light)** | `Continue learning` (`72%`) | `6. Result (Light)` | Progress-ring card |
| **3. Home (Light)** | `See all` | `9. Notebook` | Header action |
| **3. Home (Light)** | 4 Recent Scan cards | `6. Result (Light)` | All 4 point to identical Result page |
| **3. Home (Light)** | Bottom Nav (5 slots) | Home, Notebook, Camera, Quiz, Profile | Active: `Home` |
| **3b. Home (Dark)** | Profile avatar, `See all`, Notebook/Quiz/Profile | Light-mode screens | **Breaks dark theme continuity** |
| **3b. Home (Dark)** | `Scan an object` / FAB | `4b. Camera (Dark)` | Keeps dark theme |
| **3b. Home (Dark)** | Continue / 4 Recent Scans | `6b. Result (Dark)` | Keeps dark theme |
| **4. Camera (Light)** | `Close` (`close`) | `3. Home (Light)` | Top-left glass circle |
| **4. Camera (Light)** | Shutter (`photo_camera`) | `5. Analyzing` | Center gradient button |
| **4. Camera (Light)** | Tips (`help_outline`) | `12. States` | Bottom-right glass circle |
| **4b. Camera (Dark)** | `Close` | `3b. Home (Dark)` | Keeps dark theme |
| **4b. Camera (Dark)** | Shutter | `5. Analyzing` | **Breaks dark theme** |
| **4b. Camera (Dark)** | Tips | `12. States` | **Breaks dark theme** |
| **5. Analyzing** | `3-Phase Motor · 96%` pill | `6. Result (Light)` | Manual click; no auto-advance timer |
| **5. Analyzing** | `Cancel` | `4. Camera (Light)` | Returns to light camera even from dark flow |
| **6. Result (Light)** | `Back` | `3. Home (Light)` | Always returns Home (ignores Notebook origin) |
| **6. Result (Light)** | `3D View` | `10. 3D Viewer` | Top-right glass pill |
| **6. Result (Light)** | `Not this?` | `12. States` | Links to generic States screen |
| **6. Result (Light)** | `Ask` | `7. Ask AI` | Primary violet CTA |
| **6. Result (Light)** | `Quiz` | `8. Quiz` | Container pill CTA |
| **6. Result (Light)** | `Save` | `9. Notebook` | Navigates immediately; no Saved confirmation toggle |
| **6b. Result (Dark)** | `Back` | `3b. Home (Dark)` | Keeps dark theme |
| **6b. Result (Dark)** | `3D View`, `Not this?`, `Ask`, `Quiz`, `Save` | Light-mode screens | **Breaks dark theme** |
| **7. Ask AI** | `Back` | `6. Result (Light)` | Returns to light result |
| **7. Ask AI** | `3D` icon button | `10. 3D Viewer` | Top-right header |
| **8. Quiz** | Bottom Nav (5 slots) | Home, Notebook, Camera, Quiz, Profile | Active: `Quiz` |
| **9. Notebook** | `Start` (`Revise today`) | `8. Quiz` | Spaced repetition CTA |
| **9. Notebook** | 4 Saved Scan cards | `6. Result (Light)` | All 4 point to same Result screen |
| **9. Notebook** | Bottom Nav (5 slots) | Home, Notebook, Camera, Quiz, Profile | Active: `Notebook` |
| **10. 3D Viewer** | `Back` | `6. Result (Light)` | Top-left circle |
| **11. Profile** | `Dark theme` row | `3b. Home (Dark)` | **One-way link**, not a stateful toggle |
| **11. Profile** | `Privacy & camera data` | `12. States` | **Placeholder link** (no Privacy screen) |
| **11. Profile** | `Sign out` | `2. Sign In` | No confirmation dialog |
| **11. Profile** | Bottom Nav (5 slots) | Home, Notebook, Camera, Quiz, Profile | Active: `Profile` |
| **12. States** | `Back` | `3. Home (Light)` | Always returns Home |
| **12. States** | `Browse saved notebook instead` | `9. Notebook` | Inside `Camera denied` state |
| **12. States** | `Retry` | `5. Analyzing` | Inside `AI timeout` state |
| **12. States** | `Retake photo` | `4. Camera (Light)` | Inside `Low confidence` state |
| **12. States** | `Scan an object` | `4. Camera (Light)` | Inside `Empty notebook` state |

---

## 4. Screen-by-Screen Specifications

### 1. Onboarding (`node_14804714031377178317`)
- **Purpose:** Introduce EchoClass value proposition across 3 slides before authentication.
- **Layout:** Gradient top canvas (`surface-container → background → surface`), top header (`EchoClass` logo + `Skip`), centered `4:3` 3D floating motor stage with cyan brackets + `AI Lab Lens` & `3-Phase Induction Motor` pills, bottom sheet (`rounded-t-xl`) with slide copy, 3 dots, and navy `Next` / `Get started` pill CTA.
- **JS State:** `goSlide(idx)` / `nextSlide()` toggles `slide-0..2`, dot width/color, and swaps `Next` → `Get started` on Slide 3.
- **Copy (3 Slides):**
  1. *"Point. Scan. Understand."*
  2. *"Inspect every part."*
  3. *"Revise with AI & quizzes."*
- **Gap:** Same hero image/label stays static across all 3 slides; no swipe gesture handler; dots are `8px` tall (`<48dp`).

### 2. Sign In (`node_12841495444347733122`)
- **Purpose:** Authenticate returning students via Google or college email/password.
- **Layout:** Centered brand header (`view_in_ar` badge + `Welcome back`), white elevated Auth Card (`Continue with Google`, `or email` divider, `College email` input, `Password` input + `Forgot?` + visibility toggle, `Sign in` primary CTA), footer (`New to EchoClass? Create account`).
- **JS State:** Password visibility toggle (`password` ↔ `text`, `visibility` ↔ `visibility_off`).
- **Gaps:** `Forgot?` is `#`, `Create account` points to Onboarding, `Sign in` bypasses validation/submit, password has pre-filled dots value `"••••••••••"`, no error/loading states.

### 3. Home (Light) & 3b. Home (Dark)
- **Purpose:** Primary discovery dashboard and launchpad into scanning/learning.
- **Layout:** Greeting header (`Good morning, Aarav Sharma` + avatar), pill search input (`Search motors, circuits, labs...`), horizontal category chips (`Machines`, `Electronics`, `Plants`, `Science`), gradient `"Scan an object"` hero card (`AI Lens Ready`), `"Continue learning"` card (`72%` SVG ring, `3-Phase Induction Motor`), `"Recent scans"` 2-column grid (4 cards: Induction Motor, Arduino Uno R3, Centrifugal Pump, DSO Oscilloscope), persistent floating bottom nav dock.
- **Gaps:** Category chips & search input are static (no filtering JS or no-results state); `Machines` is selected yet both `Machines` and `Electronics` cards show; no `"All"` chip (unlike Notebook); all 4 cards link to the same Result screen; hero card gradient is flat `#6C4CF1 → #6C4CF1`; dark variant drops `data-component-id` on cards.

### 4. Camera (Light) & 4b. Camera (Dark)
- **Purpose:** Live camera viewfinder for framing lab equipment before AI scanning.
- **Layout:** Full-screen background photo + scrim, top glass circles (`close`, `flash_off`), centered `256×256` (`w-64 h-64`) cyan corner bracket frame + `"Keep the object inside the frame"` pill, bottom capture bar (`photo_library`, `80×80` shutter button, `help_outline`).
- **Gaps:** Flash button and Gallery picker have no JS handlers/states; no zoom, focus-tap, grid, camera-switch, or capture-preview state; tips icon jumps straight to the developer-style `12. States` showcase.

### 5. Analyzing (`node_17494286539582564332`)
- **Purpose:** Show real-time AI recognition progress so students understand the wait.
- **Layout:** Captured `4:3` photo with cyan corner brackets, animated `scanSweep` horizontal cyan bar, `AI Scanning` badge, bottom-right `3-Phase Motor · 96%` pill; white Analysis Steps Card (`Analyzing object`, `Step 2 of 3`, 66% violet-blue linear bar, 3 steps: *Identifying* ✓, *Finding parts* active cyan, *Writing explanation* pending); bottom outline `Cancel` pill.
- **Gaps:** No auto-advance to Result (only clicking the `96%` pill advances); no timeout/failure transition logic; no dark-mode variant.

### 6. Result (Light) & 6b. Result (Dark)
- **Purpose:** Present AI-identified object knowledge with dual difficulty levels, audio read-aloud, and next study actions.
- **Layout:** `256px` hero photo (`h-64`) with glass `Back` + `3D View` pills; overlapping rounded-top (`-mt-lg rounded-t-xl`) bottom sheet with drag handle, `96% match` cyan badge, subject pill (`Electrical`, *Light only*), `Not this?` link, object title, `volume_up` read-aloud button, `Beginner | Advanced` segmented toggle, 4 horizontal tabs (`How it works`, `Parts`, `Uses`, `Safety`), and 3-column footer (`Ask`, `Quiz`, `Save`).
- **JS State:** Level toggle (`Beginner`/`Advanced`), tab switcher (`how`/`parts`/`uses`/`safety`), and `toggleAudio()` (*Light only*).
- **Gaps:** Sheet drag handle has no expand/collapse drag behavior; `Save` navigates straight to Notebook without toggling bookmarked state; `6b. Result (Dark)` is missing `Electrical` pill, audio toggle JS, `aria-pressed` updates, and Part #2 (`Squirrel-Cage Rotor`). Also only one sample object (`3-Phase Induction Motor`) is designed — Arduino, Pump, and Oscilloscope have no detail data.

### 7. Ask AI (`node_18359922666253362508`)
- **Purpose:** Object-scoped AI chat tutor for follow-up lab questions.
- **Layout:** Sticky top context bar (`Back`, `48×48` object thumbnail, `AI Lab Tutor` dot + title, `3D` icon button); scrollable chat log (user violet bubbles right-aligned, AI white bubbles left-aligned with `AI Answer` cyan pill, topic label, optional formula callout box); bottom horizontal suggestion chips (`Explain star-delta starter`, `Why skew rotor bars?`, `Calculate synchronous speed`) + rounded pill composer (`chat-input`, `mic` toggle, `send`).
- **JS State:** Suggestion chips append canned Q&A; form submits canned generic reply; mic button toggles cyan active state.
- **Gaps:** No typing/loading bubble, error/retry bubble, chat clear/history, voice transcript feedback, audio playback of AI replies, or dark-mode variant.

### 8. Quiz (`node_16751329030023990777`)
- **Purpose:** Test mastery with MCQs tied to a scanned object and report updated mastery.
- **Layout:** Header (`Motor Mastery Quiz`, `2 / 5`) + `40%` gradient progress bar; Question View (question card, 4 pill option buttons `A–D` with correct green/error red feedback states, explanation banner, navy `View score summary` CTA); hidden Score Summary View (`emoji_events`, `4 / 5 Correct`, `"Mastery increased to 84%..."`, `Back to questions`); persistent floating bottom nav dock.
- **JS State:** `pickOption(idx, isCorrect)` updates borders/icons (note: explanation box copy stays hardcoded even if wrong answer is picked!); `showScore()` / `showQuestion()` toggles views.
- **Gaps:** Only 1 question (`2 / 5`) is populated; no `Next question`, `Previous`, `Retry quiz`, quiz-topic selector (when entering via bottom nav), or `Back to Home/Result` from Score Summary; no empty state when user has no scans; no dark-mode variant.

### 9. Notebook (`node_3302372123632812977`)
- **Purpose:** Persistent library of saved scans with spaced-repetition revision and mastery tracking.
- **Layout:** Header (`Notebook`, `14 saved`), horizontal filter chips (`All`, `Machines`, `Electronics`, `Needs review`), gradient `"Revise today"` action card (`3 items due before Friday lab`, `Start` white pill → Quiz), vertical list of 4 saved scan cards (`64×64` thumbnail, title, mastery %, subject & note count, horizontal mastery bar colored green/violet/amber), persistent floating bottom nav dock.
- **Gaps:** Says `14 saved` while showing 4 items (no pagination/scroll indicator); filter chips have no JS; no search, sort, swipe-to-delete/unsave, custom user notes editor, or empty-state wiring; `Needs review` shows Centrifugal Pump (`45%`) but has no filter behavior; no dark-mode variant.

### 10. 3D Viewer (`node_11598574817944537181`)
- **Purpose:** Inspect an object's sub-parts spatially and launch AR placement.
- **Layout:** Lavender gradient stage, top header (`Back`, `3-Phase Motor / Interactive 3D Model`, decorative `3d_rotation` badge), `4:3` stage with static motor image + 3 tappable glass part pins (`Stator`, `Rotor`, `Cooling fins`), hint row (`swipe` `"Tap a part label to inspect"`) + pill rotation controls (`rotate_left`, `restart_alt`, `rotate_right`), bottom rounded-top sheet showing `Selected component`, spec pill (`Copper · Class F`), part title/description, and full-width primary `"View in AR"` button.
- **JS State:** `rotateModel(±15)` applies CSS 2D `rotate(...) scale(1.06)` (placeholder for real WebGL/Sceneform 3D orbit); `resetRotation()`; `selectPart(...)` updates pin borders/dots and sheet text.
- **Gaps:** `"View in AR"` button has **no link or action** (no AR Camera Placement screen exists!); no pinch/zoom, explode-view, or real 3D drag handler; no loading/model-unavailable state; no dark-mode variant.

### 11. Profile (`node_8031249086204916904`)
- **Purpose:** Display student profile, learning metrics, app preferences, and sign out.
- **Layout:** Centered `80×80` avatar with `school` badge, name (`Aarav Sharma`), course pill (`Diploma in Electrical Engg · Sem 4`), 3-column stat tiles (`42 Scans`, `84% Mastery`, `12d Streak`), Settings Card (`Language`: `English | தமிழ்`, `Dark theme` link/switch graphic, `Privacy & camera data` chevron row), red `Sign out` pill button, persistent floating bottom nav dock.
- **JS State:** `setLang('en' | 'ta')` toggles active pill only (no translated text).
- **Gaps:** No Edit Profile / edit course-semester screen; Dark theme is a one-way `<a>` link to `Home (Dark)` rather than a global persisted switch; Privacy row points to `12. States` instead of a Privacy policy/data screen; Sign out has no confirmation prompt; no notification/offline-storage/delete-account controls; no dark-mode variant.

### 12. States (`node_5750514011894065725`)
- **Purpose:** Reference showcase of 5 edge/error/empty system states.
- **Layout:** Header (`Back`, `Edge & Empty States`), 5 scrollable tab pills (`Camera denied`, `Offline`, `AI timeout`, `Low confidence`, `Empty notebook`), centered white state card (`64×64` colored circle icon, optional badge, title, body, primary CTA, optional secondary link).
- **State Details:**
  1. **Camera denied** (`error`, `no_photography`) — *"Camera access needed"*, `Open settings` (unwired button), `Browse saved notebook instead` → Notebook.
  2. **Offline** (`warning`, `wifi_off`) — *"You are offline"*, `Check connection` (unwired navy button).
  3. **AI timeout** (`error`, `hourglass_disabled`) — *"Analysis timed out"*, `Retry` → Analyzing.
  4. **Low confidence** (`warning`, `center_focus_weak`, `41% match`) — *"Hard to identify clearly"*, `Retake photo` → Camera.
  5. **Empty notebook** (`primary`, `book_2`) — *"Your notebook is empty"*, `Scan an object` → Camera.
- **Gaps:** `Open settings` and `Check connection` have no handlers; missing **No search results**, **Quiz empty / failed load**, **Ask AI error/rate-limit**, **Auth error**, and **AR unsupported** states; no dark-mode variant.

---

## 5. Missing Screens & Incomplete User Journeys Summary

| Priority | Missing Screen / Gap | Evidence in Stitch |
|---|---|---|
| **P0** | **Create Account / Sign Up** | `2. Sign In` `"Create account"` loops back to `1. Onboarding`. |
| **P0** | **Forgot Password / Reset** | `2. Sign In` `"Forgot?"` is a dead `#` link. |
| **P0** | **AR Camera Placement View** | `10. 3D Viewer` `"View in AR"` button has no target screen or handler. |
| **P0** | **Dark Mode for 9 Remaining Screens** | Only Home, Camera, Result exist in dark mode; cross-links dump users back into light mode. |
| **P0** | **Real-Time Global Dark Toggle** | `11. Profile` links one-way to `3b. Home (Dark)` with no way back to light mode. |
| **P1** | **Privacy & Camera Data Screen** | `11. Profile` row links to `12. States` as a placeholder. |
| **P1** | **Edit Profile / Academic Program** | No screen to edit name, avatar, branch, or semester shown on Profile header. |
| **P1** | **Gallery Image Preview / Crop** | `4. Camera` has a `photo_library` button with no picker/preview flow. |
| **P1** | **Quiz Topic Selector / Multi-question Flow** | Bottom-nav `Quiz` opens mid-quiz (`2 / 5`) on Induction Motor; no `Next question` button or quiz hub. |
| **P1** | **Saved Note Detail / Personal Notes Editor** | `9. Notebook` cards say `"12 notes"`, `"8 notes"`, `"6 notes"`, but no notes viewer/editor exists. |
| **P1** | **"Not this?" Misidentification Picker** | `6. Result` `"Not this?"` jumps to generic `12. States` instead of letting students pick alternatives or report a wrong match. |
| **P1** | **Tamil (`தமிழ்`) Localized Content** | `11. Profile` includes a `தமிழ்` toggle, but zero Tamil copy or font exists. |
| **P2** | **Search Results & Empty Search State** | `3. Home` search input has no results view or zero-match state. |
| **P2** | **Saved Confirmation Feedback** | `6. Result` `Save` jumps straight to Notebook without toast / saved-bookmark state. |
| **P2** | **Inline Chat Error / Typing Indicator** | `7. Ask AI` lacks AI loading/typing, retry, and voice-recording overlay states. |
| **P2** | **Onboarding Slide-Specific Visuals** | Slides 1–3 reuse the exact same image & badge label. |
| **P2** | **Multi-Object Sample States** | All cards across Home & Notebook route to the same Induction Motor Result screen. |
