# EchoClass — Project Requirements & Gap Analysis (`PROJECT_REQUIREMENTS.md`)

> **Source Basis:** Strictly derived from Google Stitch project **EchoClass AR Learning App** (`projects/7579748618537093118`, `DESIGN_V2`) — 15 exported screens and **EchoClass — Design System**.  
> **Non-Invention Policy:** No features unsupported by the Stitch design have been added. Unresolved gaps or un-designed flows are explicitly marked as **Missing / TBD** pending stakeholder review.  
> **Status:** Analysis complete — awaiting review before selecting tech stack or starting implementation.

---

## 1. Product Summary & Target User

**EchoClass** is a mobile visual learning companion for **engineering and diploma students**. Students point their phone camera at real-world lab equipment, motors, circuits, and apparatus to receive AI-powered identification, Beginner/Advanced explanations, interactive 3D part inspection, contextual AI tutoring, mastery quizzes, and a personal revision notebook.

- **Representative Persona (from Stitch copy):** `Aarav Sharma` — *Diploma in Electrical Engineering · Semester 4* (college email pattern: `aarav.mech@polytech.edu`), studying in English with a Tamil (`தமிழ்`) language toggle available.
- **Subject Categories Evidenced:** `Machines`, `Electronics`, `Plants`, `Science` (sample objects: *3-Phase Induction Motor*, *Arduino Uno R3*, *Centrifugal Pump*, *DSO Oscilloscope*).

---

## 2. Scope Boundaries

### Supported by Stitch Design (In Scope)
- 3-slide onboarding walkthrough
- Google SSO + college email/password sign-in UI
- Home dashboard with search, category filter chips, scan launcher, continue-learning ring, and recent scans
- Camera viewfinder with cyan framing brackets, flash toggle, gallery shortcut, and help/tips link
- 3-step AI analysis progress view
- Scan result sheet with match confidence, category tag, read-aloud audio toggle, Beginner/Advanced switch, 4 tabs (`How it works`, `Parts`, `Uses`, `Safety`), and `Ask` / `Quiz` / `Save` actions
- Contextual AI Lab Tutor chat with suggestion chips, text input, mic toggle, and formula callouts
- Multiple-choice mastery quiz with answer feedback, explanation banner, and score summary
- Saved Engineering Notebook with category filters, spaced-repetition `"Revise today"` card, and mastery progress bars
- Interactive 3D model stage with tappable part pins, rotation controls, selected-part spec sheet, and `"View in AR"` trigger
- Student profile with stats (`Scans`, `Mastery`, `Streak`), Language (`English` / `தமிழ்`), Dark Theme switch, Privacy link, and Sign Out
- 5 core system/error/empty states (`Camera denied`, `Offline`, `AI timeout`, `Low confidence`, `Empty notebook`)
- Light & Dark theme design system tokens

### **Not** Evidenced in Stitch Design (Out of Scope Unless Explicitly Requested)
- Payments, subscriptions, or freemium tiers
- Teacher/faculty dashboards, classroom management, or assignments
- Social feeds, peer leaderboards, or sharing scans with friends
- Admin console / CMS
- Push notification center or reminder scheduler UI
- Multi-device web/desktop portal layouts

---

## 3. Functional Requirements (Mapped 1:1 to Stitch)

| ID | Area | Requirement | Evidence Screen(s) | Status in Design |
|---|---|---|---|---|
| **FR-01** | Onboarding | Display 3 sequential intro slides (`Next` → `Get started`) with slide indicator dots and `Skip` shortcut to Sign In. | `1. Onboarding` | Designed *(static image across slides)* |
| **FR-02** | Auth | Support `"Continue with Google"` and college email/password sign-in with show/hide password toggle. | `2. Sign In` | Partial *(no Sign Up, Forgot Password, validation, or auth error)* |
| **FR-03** | Home | Display greeting + avatar link, search input, category filter chips (`Machines`, `Electronics`, `Plants`, `Science`), primary Scan hero card, Continue Learning ring card, and 2-col Recent Scans grid. | `3. Home (L)`, `3b. Home (D)` | Partial *(search/filter logic & empty search state un-designed)* |
| **FR-04** | Camera | Provide full-screen camera viewfinder with cyan scan brackets, framing hint, Close, Flash toggle, Gallery picker, Capture shutter, and Tips link. | `4. Camera (L)`, `4b. Camera (D)` | Partial *(no Flash-on icon, Gallery preview/crop, or runtime permission prompt)* |
| **FR-05** | Analysis | Display captured image with animated cyan scan line, `AI Scanning` badge, confidence preview pill, 3-step progress (`Identifying`, `Finding parts`, `Writing explanation`), linear progress bar, and Cancel action. | `5. Analyzing` | Partial *(auto-advance & timeout error transition need logic)* |
| **FR-06** | Scan Result | Show hero photo, `Back` & `3D View` pills, confidence badge (`96% match`), subject chip, `"Not this?"` link, read-aloud TTS toggle, `Beginner \| Advanced` toggle, 4 tabs (`How it works`, `Parts`, `Uses`, `Safety`), and `Ask` / `Quiz` / `Save` actions. | `6. Result (L)`, `6b. Result (D)` | Partial *(Dark missing metadata/part/JS; no Save-confirmation toggle; no misidentification picker)* |
| **FR-07** | Ask AI | Provide object-scoped chat tutor displaying thumbnail header + `3D` shortcut, user/AI message bubbles, formula callout box, 3 horizontal suggested prompts, text input, voice mic toggle, and Send button. | `7. Ask AI` | Partial *(no typing/loading, error/retry, or voice transcript UI)* |
| **FR-08** | Quiz | Present question progress (`N / Total`), progress bar, object context, 4 pill choices (`A–D`) with correct/incorrect feedback icons & explanation banner, and Score Summary view updating Mastery %. | `8. Quiz` | Partial *(only 1 Q; no Next/Retry/Quiz Hub/empty state)* |
| **FR-09** | Notebook | Show saved count, category/status filters (`All`, `Machines`, `Electronics`, `Needs review`), `"Revise today"` spaced-repetition CTA → Quiz, and saved object rows with note counts & color-coded mastery bars. | `9. Notebook` | Partial *(no filter JS, sort/search, delete/unsave, or personal notes editor)* |
| **FR-10** | 3D & AR | Render interactive 3D object stage with tappable part pins, rotate left/right/reset controls, selected-component spec sheet, and `"View in AR"` action. | `10. 3D Viewer` | Partial *(uses static JPEG + 2D rotate; no AR placement screen)* |
| **FR-11** | Profile | Display student avatar + school badge, name, program/semester pill, 3 stat tiles (`Scans`, `Mastery`, `Streak`), `Language` (`English` / `தமிழ்`), `Dark theme`, `Privacy & camera data`, and `Sign out`. | `11. Profile` | Partial *(no Edit Profile, Privacy screen, Tamil copy, or stateful Dark toggle)* |
| **FR-12** | System States | Provide dedicated recovery/empty views for Camera Denied, Offline, AI Timeout, Low Confidence (`41% match`), and Empty Notebook. | `12. States` | Partial *(unwired `Open settings` / `Check connection`; missing Search Empty, Auth Error, AR Unsupported)* |

---

## 4. Non-Functional Requirements

| Category | Requirement (Grounded in Design System & Audit) |
|---|---|
| **Platform** | Mobile-first Android Material 3 ergonomics (reference `390px` portrait viewport); web/PWA or native/cross-platform stack **TBD** (not prescribed by Stitch). |
| **Touch Targets** | All interactive controls `>= 48dp × 48dp` (fix Onboarding dots & Sign In `"Forgot?"` link). |
| **Accessibility** | Maintain WCAG 2.1 AA contrast (`>= 4.5:1` normal text, `>= 3:1` icons/large). Never place white text on `#22D3EE`. Address flagged warning-icon contrast (`2.15:1` on white) and `#6C4CF1` on `#E7E0FF` (`4.19:1`). Add `aria-pressed`/`aria-checked`/`aria-selected` consistently and support `prefers-reduced-motion` on `scanSweep`. |
| **Offline Support** | Copy on `12. States (Offline)` commits to: *"Saved notebook items remain readable offline. Connect to Wi-Fi or mobile data to run AI scans."* Local caching/storage of Notebook entries & assets is therefore required. |
| **Localization** | UI must support `English` and `தமிழ்` (Tamil) per `11. Profile`, including a Tamil-capable font family and layout tolerance for longer labels in 3-column footers/stats. |
| **Theming** | Full Light & Dark mode using the token pairs in [`DESIGN.md`](DESIGN.md) (`darkMode: 'class'`). Global persisted preference must apply consistently to **all 12 core screens**, not just Home/Camera/Result. |
| **Performance & Assets** | Replace inline base64 JPEGs (currently `534 KB–761 KB` each; `Home` HTML is `4.8 MB`!) with optimized, compressed external/bundled assets (WebP/AVIF or sized JPEGs). Subset or bundle `Material Symbols Outlined` and `Plus Jakarta Sans`. |
| **Privacy & Camera Data** | App explicitly exposes a `"Privacy & camera data"` entry and states `"Your photo is still saved"` on AI timeout (`12. States`). Data retention/deletion policy copy is needed. |
| **Responsive Behavior** | Support narrow Android widths (`320px–360px`) through standard phones (`390px–430px`) by replacing fixed `w-[358px]` nav dock width with fluid inset sizing and adding safe-area insets + keyboard handling. |

---

## 5. Domain Data Entities (Inferred Strictly from UI Fields)

No speculative backend architecture — only fields visibly displayed across the 15 Stitch screens:

- **`UserProfile`:** `name`, `avatarUrl`, `program` (e.g., *Diploma in Electrical Engg*), `semester` (*Sem 4*), `email`, `scanCount` (*42*), `overallMasteryPct` (*84%*), `streakDays` (*12d*).
- **`AppPreferences`:** `language` (`"en" | "ta"`), `theme` (`"light" | "dark"`).
- **`ScannedObject`:** `id`, `title`, `category` (`Machines | Electronics | Plants | Science`), `subjectTag` (e.g., *Electrical*), `photoUrl`, `model3dAsset` *(format TBD)*, `matchConfidencePct` (*96%* / *41%*), `scannedAt`, `explanationBeginner`, `explanationAdvanced`, `keySpec` (`label`, `value` — e.g., *Rated speed / 1,440 RPM*), `usesSummary`, `safetyNote`, `audioScript` *(or TTS of active tab/level)*.
- **`ObjectPart`:** `id`, `objectId`, `order`, `name` (*Stator Windings*), `specBadge` (*Copper · Class F*), `description`, `pinPosition` `(x, y)`.
- **`ChatMessage`:** `id`, `objectId`, `sender` (`user | ai`), `text`, `topicTag?`, `formulaCallout?`, `createdAt`.
- **`Quiz` & `QuizQuestion`:** `quizId`, `objectId`, `title`, `questions[]` (`prompt`, `options[A..D]`, `correctIndex`, `explanation`), `score`, `total`, `updatedMasteryPct`.
- **`NotebookEntry`:** `objectId`, `savedAt`, `notesCount`, `masteryPct`, `needsReview` (boolean / due status for `"Revise today"`), `dueLabel`.

---

## 6. Missing Screens, Parity Bugs & Open Decisions Before Coding

### Must Decide / Resolve Before Implementation (P0)
1. **Authentication scope:** Should we build **Create Account / Sign Up** and **Forgot Password** screens (currently dead/looping links on `2. Sign In`), or use Google SSO only?
2. **AR Placement experience:** What should happen when tapping **`View in AR`** on `10. 3D Viewer`? (WebXR/ARCore/Scene Viewer vs deferred placeholder vs dedicated AR placement mockup?)
3. **3D model source:** Stitch uses a static JPEG (`motor_3d_lavender.jpg`) with CSS 2D rotation. Will real `.glb`/`.gltf` 3D models be used, or an interactive turntable/image-pin viewer initially?
4. **Dark Mode completion:** Approve generating/applying the existing Dark Mode tokens (`#0B0D24`, `#161A3A`, `#9B85FF`, `#2C3366`) consistently to the **9 screens** that lack dark Stitch mockups.
5. **AI / Vision backend vs mock data:** Confirm whether phase 1 uses real Vision/LLM APIs, TTS (`volume_up`), and Speech-to-Text (`mic`), or structured local mock data for the UI shell.

### High-Value UX Decisions (P1)
6. **Missing secondary screens:** Privacy & Camera Data page, Edit Profile, Gallery crop/preview, Quiz topic selector + multi-question Next flow, Notebook notes viewer/editor, and `"Not this?"` misidentification flow.
7. **Tamil (`தமிழ்`) scope:** Is Tamil translation required in v1 (with `Noto Sans Tamil` fallback), or deferred behind the UI toggle?
8. **Parity cleanup (preserving Stitch design):**
   - Restore missing `Electrical` pill, `Parts` item #2, `aria-pressed`, and audio toggle behavior on `6b. Result (Dark)`.
   - Confirm whether hero cards (`Home`, `Notebook`) should keep flat `#6C4CF1` or use `gradient-start → gradient-end` (`#6C4CF1 → #2F6BFF`).
   - Add `"All"` chip to `Home` (matching `Notebook`) or confirm `Machines` as default filter.
   - Standardize `Capture` vs `Scan` in `Camera` `aria-label`.
9. **Tech stack decision:** Confirm target platform (e.g., Flutter / React Native / Android Kotlin Compose / React + Capacitor / Next.js PWA) — not chosen yet, awaiting your review of these 4 documents.

---

## 7. Pre-Implementation Review Checklist

- [ ] Review all 15 screen mappings and navigation edges in [`SCREEN_FLOW.md`](SCREEN_FLOW.md).
- [ ] Confirm color tokens, dark mode rules, and contrast notes in [`DESIGN.md`](DESIGN.md).
- [ ] Confirm shared component extraction list in [`COMPONENTS.md`](COMPONENTS.md).
- [ ] Answer the P0/P1 decisions in Section 6 above.
- [ ] Confirm target framework/stack before any project scaffolding or code generation begins.
