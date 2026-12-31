# EchoClass — Revised Implementation Plan (`IMPLEMENTATION_PLAN.md`)

> **Design Baseline:** Approved Stitch specifications — [DESIGN.md](DESIGN.md), [SCREEN_FLOW.md](SCREEN_FLOW.md), [COMPONENTS.md](COMPONENTS.md), and [PROJECT_REQUIREMENTS.md](PROJECT_REQUIREMENTS.md) (Stitch project `projects/7579748618537093118`, 15 screens).  
> **Status:** Revised plan ready for review. **No application code has been written.**

---

## 1. Locked Scope & Stack (v1 — Android Only, Firebase Spark Free Plan)

| Layer | Choice | Package (`flutter pub add`) | Notes |
|---|---|---|---|
| Mobile frontend | Flutter + Dart (**Android only**) | Flutter `3.41.6` (stable), Dart `3.11.4` | Local SDK at `C:\src\flutter\bin\flutter` |
| UI design | Material 3 | `useMaterial3: true` + custom `ThemeData` | Exact Stitch tokens (`DESIGN.md`) |
| State management | Riverpod | `flutter_riverpod` | Providers & Notifiers |
| Navigation | GoRouter | `go_router` | Declarative routing, shell tabs, auth redirect |
| Camera & Gallery | Flutter Camera + Image Picker | `camera`, `image_picker`, `flutter_image_compress` | Live viewfinder + gallery import + JPEG compression |
| Local photo storage | On-device app storage | `path_provider` | Replaces Firebase Storage (Spark plan) |
| Permissions & Network | OS permissions & connectivity | `permission_handler`, `connectivity_plus` | Camera permission + offline guard |
| AI engine & SDK | `gemini-4-hydrogen` via Firebase AI Logic (Gemini Developer API) | `firebase_ai` | Low thinking level, response-time measurement |
| Authentication | Firebase Auth (**Google Sign-In only**) | `firebase_auth`, `google_sign_in`, `flutter_svg` | No email/password, sign up, or forgot password |
| Database | Cloud Firestore (offline cache enabled) | `cloud_firestore` | Text data only; photos stay on device |
| Security | Firebase App Check | `firebase_app_check` | Debug provider (dev) + Play Integrity (release) |
| Local prefs | Key-value preferences | `shared_preferences` | Onboarding flag, theme mode |
| Fonts & Icons | Plus Jakarta Sans + Material Symbols Outlined | `google_fonts`, `material_symbols_icons` | Exact Stitch typography & `FILL=1` active icons |
| Foundation | Firebase Core | `firebase_core` | Initialized before App Check & all services |
| Testing & Lints | Built-in + Mocktail | `flutter_test`, `integration_test`, `mocktail`, `flutter_lints` | Fixtures live strictly inside `test/` |

> **Package Rule:** Always install dependencies via `flutter pub add <package>` (or `flutter pub add dev:<package>`). **Do not copy version numbers from plans.**

### Explicit Non-Goals (Out of Scope for v1)
- **No iOS** (no `ios/`, no `Info.plist`, no App Attest/DeviceCheck, no iOS build target).
- **No Firebase Storage** (free Spark plan — zero cloud image uploads).
- **No email/password auth**, Sign Up, or Forgot Password.
- **No fake data, mock scans, or canned AI responses** anywhere inside `lib/`. Test fixtures exist strictly in `test/`.

---

## 2. AI Architecture Rules (Enforced Across All Phases)

1. **Single Model Config File:** `lib/core/constants/ai_models.dart` holds the **only** model string (`gemini-4-hydrogen`) and shared `GenerationConfig` / timeout constants. Never repeat the model ID anywhere else.
2. **Gemini Developer API via Firebase AI Logic:** Use `FirebaseAI.googleAI().generativeModel(...)` with `model: AiModels.geminiModel`.
3. **Low Thinking Level:** Configure `GenerationConfig(thinkingConfig: ThinkingConfig.withThinkingLevel(ThinkingLevel.low))` *(verify exact factory name when `flutter pub add firebase_ai` resolves in Phase 1/3)*.
4. **Measure Response Time:** Wrap every Gemini call (`analyzeImage`, `sendTutorMessage`, `generateQuiz`) with a `Stopwatch`, recording elapsed milliseconds in a typed result field and debug/structured logs (verify real latency during Phase 3, 5, and 6 testing).
5. **Qualitative Confidence Only:** Display identification confidence as **`High`**, **`Medium`**, or **`Low`** — **never** a percentage (mapped from Gemini's structured enum/score in `Result` and `Low confidence` state).
6. **On-Demand Quiz Generation:** Generate quiz questions **only when the user opens a quiz** (never during image analysis on `5. Analyzing`).
7. **Prompts Isolated from UI:** Store every prompt and JSON response schema in dedicated files outside presentation widgets:
   - `lib/features/analyzing/prompts/vision_analysis_prompt.dart`
   - `lib/features/ask_ai/prompts/tutor_chat_prompt.dart`
   - `lib/features/quiz/prompts/quiz_generation_prompt.dart`

---

## 3. Feature Visibility & Deviations from Google Stitch

Per the rules *"Hide buttons for features not built yet"* and *"Follow the Stitch design; tell me where you must differ"*, here is every intentional deviation from the original Stitch screens:

| Screen / Element | Original Stitch Design | v1 Implementation Difference | Reason |
|---|---|---|---|
| **2. Sign In** | Google button + `or email` divider + email/password fields + `Forgot?` + `Create account` | Keep brand header, card & `Continue with Google`; **remove/hide** email/password form, divider, `Forgot?`, and `Create account` | Scope: Google Sign-In only |
| **3. Home** | 4 hardcoded recent scans + `72%` Continue card + flat `#6C4CF1` hero gradient | Populated strictly from real Firestore scans (empty prompt when 0 scans); confirm hero gradient (`#6C4CF1 → #2F6BFF` vs `#6C4CF1`) | Rule: No fake data in app code |
| **3. Home / 9. Notebook / Nav Dock** | 5-slot dock (`Home`, `Notebook`, `FAB`, `Quiz`, `Profile`) | Phase 4 shows `Home`, `Notebook`, `FAB` only; un-hide `Quiz` in Phase 5 and `Profile` in Phase 6 | Rule: Hide unbuilt features |
| **4. Camera** | `photo_camera` shutter (`aria-label: "Capture object"`), `flash_off`, `photo_library`, `?` tips | Standardize label to `"Scan object"` per `DESIGN.md`; tips opens a concise camera-framing sheet/tip state (not full developer state switcher) | Terminology & real UX |
| **5. Analyzing** | Displays `3-Phase Motor · 96%` pill + manual tap to advance | Auto-advances on Gemini response; badge shows **`High`/`Medium`/`Low`** (no `%`) | AI rule + real async flow |
| **6. Result** | `3D View` pill, `volume_up` read-aloud, `96% match`, `Ask`/`Quiz`/`Save`, `Not this?` | - Confidence shows **`High` / `Medium` / `Low`** (no `%`)<br>- **Hide** `3D View` & `volume_up` (deferred to *Later*)<br>- **Hide** `Save` until Phase 4; **hide** `Ask` & `Quiz` until Phase 5<br>- Restore missing `Electrical` pill, Part #2, and `aria`/semantics parity in Dark Mode<br>- `Save` toggles bookmark + snackbar instead of jumping straight to Notebook<br>- `Back` pops to actual caller (Home or Notebook)<br>- `Not this?` lets user retake / re-scan *(no misidentification picker screen designed)* | Scope, AI rules, Stitch parity bugs & hidden unbuilt features |
| **7. Ask AI** | `3D` icon button (top-right) + `mic` button + canned JS replies | **Hide** `3D` icon and `mic` button; real Gemini multi-turn responses; show typing/loading & inline retry bubble | Deferred to *Later*; no fake AI |
| **8. Quiz** | Mid-quiz (`2 / 5`), 1 static Q, static explanation, no `Next`, no loading state | Starts on-demand with Gemini generation loading state; supports `Next question` → `Score summary`, dynamic explanation matching selected choice | On-demand AI rule + real quiz flow |
| **9. Notebook** | `14 saved`, 4 hardcoded cards | Real Firestore saved scans only; shows `12. States (Empty notebook)` when 0 saved; missing-local-photo placeholder if opened on another device | No fake data; Spark plan local photos |
| **11. Profile** | `Language (English \| தமிழ்)`, one-way `Dark theme` link, `Privacy & camera data` → States | **Hide** `Language` row (Tamil deferred to *Later*); make `Dark theme` a real stateful global toggle; **hide** `Privacy & camera data` (or replace with simple in-app note on local photos + Gemini processing — confirm at review); real Google photo/name + Firestore stats; `Sign out` confirmation dialog | Scope + dark-mode continuity |
| **1. Onboarding** | Static hero image across 3 slides; Slide 2 says *"interactive 3D labels"*; `8px` dots | Slide 2 copy note: confirm trimming *"interactive 3D labels"* for v1 until 3D ships; wrap `8px` dots in `48dp` tap targets | Scope alignment + Material 3 touch target |
| **Nav Dock Width** | Hardcoded `w-[358px]` | Fluid width (`width: calc(100% - 32px)`, max `358px`) + Android gesture-bar `SafeArea` | Prevents overflow on `320–360px` phones |
| **Dark Mode** | Designed on only 3 of 12 screens | Apply Stitch dark tokens (`#0B0D24`, `#161A3A`, `#9B85FF`, `#2C3366`) to **all** v1 screens | Consistent theming |
| **Warning Icon Contrast** | `#F59E0B` on `#FFFFFF` (`2.15:1` fail) | Confirm darkening amber icon shade slightly on white surfaces if strict `3:1` needed | WCAG 2.1 non-text contrast |

---

## 4. Target Folder Structure (`lib/` — Android v1)

```text
lib/
├── main.dart                  # Firebase, App Check (debug/release), SharedPreferences
├── app.dart                   # MaterialApp.router (M3 Light/Dark, GoRouter)
├── firebase_options.dart      # Generated by flutterfire configure (Android only)
├── core/
│   ├── constants/
│   │   ├── ai_models.dart     # SINGLE place for 'gemini-4-hydrogen' + thinking/timeout config
│   │   ├── app_assets.dart    # Onboarding/fallback asset constants (no fake scan data)
│   │   └── app_categories.dart
│   ├── errors/
│   │   ├── app_exception.dart
│   │   └── failure_mapper.dart
│   ├── models/                # ScannedObject, ObjectPart, ConfidenceLevel, ChatMessage,
│   │                          # QuizQuestion, QuizAttempt, UserProfile, AppPreferences
│   ├── providers/             # firebase_providers.dart, connectivity_provider.dart,
│   │                          # theme_mode_provider.dart, prefs_provider.dart
│   ├── router/                # app_routes.dart, app_router.dart, auth_redirect.dart
│   ├── services/              # permission_service.dart, prefs_service.dart, local_photo_service.dart
│   ├── theme/                 # app_colors.dart, app_typography.dart, app_radii.dart,
│   │                          # app_spacing.dart, app_shadows.dart, app_motion.dart, app_theme.dart
│   ├── utils/                 # image_utils.dart, validators.dart, formatters.dart
│   └── widgets/               # Shared components built strictly in the phase that needs them
└── features/
    ├── camera/                # Phase 3 (+ Phase 2 components)
    ├── analyzing/             # Phase 3 (+ prompts/vision_analysis_prompt.dart)
    ├── result/                # Phase 3 (+ Phase 2 components)
    ├── states/                # Phase 3 (reusable Camera Denied / Offline / Timeout / Low Conf / Empty)
    ├── auth/                  # Phase 4 (Google Sign-In only)
    ├── home/                  # Phase 4
    ├── notebook/              # Phase 4
    ├── ask_ai/                # Phase 5 (+ prompts/tutor_chat_prompt.dart)
    ├── quiz/                  # Phase 5 (+ prompts/quiz_generation_prompt.dart)
    ├── onboarding/            # Phase 6
    └── profile/               # Phase 6
test/
├── fixtures/                  # Test-only JSON/model fixtures (NEVER imported by lib/)
├── unit/
├── widget/
├── golden/                    # Phase 6 Stitch comparison baselines
└── integration_test/
```

---

## 5. Implementation Phases (1–6)

```mermaid
flowchart LR
    P1["P1: Setup + Firebase + App Check Debug"] --> P2["P2: Theme + Camera/Analyzing/Result UI"]
    P2 --> P3["P3: Camera/Gallery -> Gemini -> Result"]
    P3 --> P4["P4: Google Sign-In + Firestore + Home + Notebook"]
    P4 --> P5["P5: Ask AI + On-Demand Quiz"]
    P5 --> P6["P6: Onboarding + Profile + Dark Check + Release + Stitch"]
```

---

### Phase 1: Setup & Firebase (Including App Check Debug Provider)

#### Files to Create or Modify
- **Create:** Android-only Flutter scaffold (`flutter create --platforms=android .` preserving all existing `*.md` docs).
- **Create:** `lib/main.dart`, `lib/app.dart`, `lib/firebase_options.dart` *(via `flutterfire configure --platforms=android`)*, `firebase.json`.
- **Create:** `lib/core/constants/ai_models.dart` *(contains `gemini-4-hydrogen`, `ThinkingLevel.low`, request timeout)*.
- **Create:** `lib/core/constants/app_assets.dart`, `lib/core/services/prefs_service.dart`, `lib/core/providers/firebase_providers.dart`.
- **Create:** `lib/core/widgets/bootstrap_error_app.dart` *(minimal error fallback if Firebase/App Check init fails)*.
- **Extract:** Only static brand/non-fake visual assets needed (e.g., `motor_3d_lavender.jpg` for Onboarding hero in Phase 6 — **do not** bundle fake student avatar or lab scan photos into app data!).
- **Modify:**
  - `android/app/build.gradle.kts` (`minSdk = 24`, applicationId matching Firebase Android app).
  - `android/app/src/main/AndroidManifest.xml` (`INTERNET`, `CAMERA`).
  - `analysis_options.yaml` (strict lints via `flutter_lints`).

#### Dependencies Required (`flutter pub add`)
```bash
flutter pub add flutter_riverpod go_router firebase_core firebase_app_check firebase_ai shared_preferences google_fonts material_symbols_icons
flutter pub add dev:mocktail dev:flutter_lints
```

#### Implementation Details
1. Scaffold Android-only Flutter project (zero `ios/` directory).
2. Register the Android app in Firebase Console (Spark plan), enable **Firebase AI Logic (Gemini Developer API)**, and run `flutterfire configure --platforms=android`.
3. In `main.dart`, initialize inside a `try/catch`:
   - `WidgetsFlutterBinding.ensureInitialized()`
   - `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`
   - `FirebaseAppCheck.instance.activate(providerAndroid: kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider())` *(verify exact parameter name for `firebase_app_check` after `flutter pub add`)*
   - Log the App Check debug token in debug mode so it can be registered in Firebase Console → App Check → Manage debug tokens.
   - `SharedPreferences.getInstance()`
4. Define `AiModels.geminiModel = 'gemini-4-hydrogen'` in `lib/core/constants/ai_models.dart` — nowhere else.
5. Configure minimal temporary route `/` displaying a clean bootstrap check message (replaced in Phase 3 with `/camera`).

#### Error States
- Firebase or App Check initialization failure renders `BootstrapErrorApp` with readable error summary and a `Retry` button (never hangs on a blank white screen).
- Uncaught errors hooked to `FlutterError.onError` and `PlatformDispatcher.instance.onError` for safe logging.

#### Expected Output
- Android-only Flutter app compiling cleanly with Firebase Core, App Check debug provider, and `AiModels` constant configured.
- App Check debug token verified in Firebase Console.

#### Testing Criteria
- `flutter analyze` exits with `0` issues.
- Unit test verifies `AiModels` constants and `PrefsService` read/write/fallback behavior.
- Widget test verifies `BootstrapErrorApp` renders message and `Retry` callback.
- Debug run on Android emulator/device logs successful Firebase init and App Check debug token without exceptions.

---

### Phase 2: Theme & Components for Camera, Analyzing, and Result Only

#### Files to Create or Modify
- **Theme (`lib/core/theme/`):**
  - `app_colors.dart` (`ThemeExtension<EchoColors>` + all Light/Dark/Accent/Status hex tokens)
  - `app_typography.dart` (13 `Plus Jakarta Sans` styles + `tabularFeatures` helper)
  - `app_radii.dart` (`sm: 8`, `md: 16`, `lg: 24`, `xl: 28`, `full: 9999`)
  - `app_spacing.dart` (`xs: 4`, `sm: 8`, `md: 16`, `lg: 24`, `xl: 32`, `x2l: 48`)
  - `app_shadows.dart` (Light violet ambient shadows vs Dark hairline borders)
  - `app_motion.dart` (`120ms`, `280ms`, `180ms`, Stitch cubic curves)
  - `app_theme.dart` (`lightTheme`, `darkTheme` with `useMaterial3: true`)
- **Shared Components ONLY for Camera, Analyzing, and Result (`lib/core/widgets/`):**
  - `echo_button.dart` (`Primary`, `SecondaryNavy`, `Tonal`, `Outline` — `minHeight: 48`)
  - `echo_icon_button.dart` (`48×48` circle: `surface`, `container`, `glassLight`, `glassDark`)
  - `echo_shutter_button.dart` (`80×80` camera shutter ring — Light gradient / Dark `dark-primary`)
  - `echo_badge.dart` (`aiCyan`, `subject`, `warningMatch`, `glassLabel`, `statusDot`)
  - `echo_scan_brackets.dart` (`md`/`lg` cyan `L`-brackets + optional `scanSweep` animation respecting `MediaQuery.disableAnimations`)
  - `echo_progress_bar.dart` (gradient linear bar for `Analyzing`)
  - `echo_analysis_step_row.dart` (completed ✓ / active cyan / pending step row)
  - `echo_bottom_sheet.dart` (`rounded-t-xl` `28px`, drag handle, light shadow / dark border)
  - `echo_segmented_control.dart` (2-up `Beginner | Advanced` pill toggle)
  - `echo_tabs.dart` (horizontal scrollable pill `tablist`: `How it works`, `Parts`, `Uses`, `Safety`)
  - `echo_info_row.dart` (spec key-value row, part description card, warning safety banner)
- *(Explicitly **not** built yet: bottom nav dock, search bar, filter chips, hero cards, progress ring, object cards, avatar, brand mark, chat bubbles, quiz options — those wait for Phases 4–6.)*

#### Dependencies Required
- None new beyond Phase 1 (`google_fonts`, `material_symbols_icons`).

#### Implementation Details
1. Translate every color, font weight, line height, letter spacing, radius override, shadow, and motion token directly from [DESIGN.md](DESIGN.md).
2. Enforce `>= 48dp` touch targets on every interactive component.
3. Never place white text on `#22D3EE` (`accent` always paired with `#14163A`).
4. Apply `backdrop-filter: blur` (`BackdropFilter`) strictly inside glass camera/result overlays.
5. Support both `Brightness.light` and `Brightness.dark` inside every component cleanly.
6. Update `lib/app.dart` to wire `AppTheme.lightTheme` and `AppTheme.darkTheme`.

#### Error States
- Graceful image placeholder/fallback inside component image slots (`errorBuilder`) when a local photo fails to decode.
- Reduced-motion fallback in `EchoScanBrackets` (static cyan scan line when `MediaQuery.disableAnimationsOf(context)` is true).
- Empty/null-safe handling in `EchoInfoRow` and `EchoTabs` (no crash on empty tab content).

#### Expected Output
- Complete Stitch-faithful Light/Dark theme + focused reusable widget kit for Camera, Analyzing, and Result.

#### Testing Criteria
- Widget tests for **every** Phase 2 component in both Light and Dark themes (using test-only strings in `test/widget/`).
- Touch-target assertions verifying `>= 48×48` on all buttons, icon buttons, shutter, segmented control options, and tabs.
- Overflow tests at `320×640` and `390×884` (e.g., long tab labels, long spec values).
- Reduced-motion widget test confirming `EchoScanBrackets` does not schedule repeating animation when `disableAnimations` is true.

---

### Phase 3: Real End-to-End Flow (Camera/Gallery → Gemini → Result)

#### Files to Create or Modify
- **Domain Models (`lib/core/models/`):**
  - `confidence_level.dart` (`enum ConfidenceLevel { high, medium, low }` + UI label helper)
  - `object_part.dart`, `scanned_object.dart` (includes `localPhotoPath`, `analysisDurationMs`, `confidence: ConfidenceLevel`)
- **Prompts (`lib/features/analyzing/prompts/`):**
  - `vision_analysis_prompt.dart` *(system instruction, user prompt, and strict structured JSON `Schema` for `gemini-4-hydrogen`)*
- **Services & Errors:**
  - `lib/core/errors/app_exception.dart`, `lib/core/errors/failure_mapper.dart`
  - `lib/core/utils/image_utils.dart` (resize + JPEG compress before Gemini call)
  - `lib/core/services/local_photo_service.dart` (save/read/delete photos in app-documents dir via `path_provider`)
  - `lib/core/services/permission_service.dart` (camera permission check/request/`openAppSettings`)
  - `lib/core/providers/connectivity_provider.dart` (`connectivity_plus`)
  - `lib/features/camera/data/camera_service.dart` (`CameraController`, flash modes, capture, lifecycle)
  - `lib/features/analyzing/data/gemini_vision_service.dart` (`FirebaseAI.googleAI()`, `AiModels.geminiModel`, `ThinkingLevel.low`, `Stopwatch` latency measurement, structured JSON parsing)
- **Controllers:**
  - `lib/features/camera/application/camera_controller.dart`
  - `lib/features/analyzing/application/analysis_controller.dart` *(3-step progression + cancel token + retry keeping local photo)*
  - `lib/features/result/application/result_controller.dart` *(Beginner/Advanced + active tab)*
- **Screens & State Widget:**
  - `lib/core/widgets/echo_state_card.dart` *(shared centered error/empty card from `12. States`)*
  - `lib/features/states/presentation/system_state_screen.dart` *(handles `cameraDenied`, `offline`, `aiTimeout`, `lowConfidence`, `genericError`)*
  - `lib/features/camera/presentation/camera_screen.dart` *(Light & Dark)*
  - `lib/features/analyzing/presentation/analyzing_screen.dart` *(Light & Dark)*
  - `lib/features/result/presentation/result_screen.dart` *(Light & Dark, parity bugs fixed)*
- **Router:** `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart` *(temporary start route: `/camera` until Phase 4 adds Google Sign-In & Home)*.

#### Dependencies Required (`flutter pub add`)
```bash
flutter pub add camera image_picker flutter_image_compress path_provider permission_handler connectivity_plus
```

#### Implementation Details
1. **Camera (`4. Camera`):** Live preview via `camera`, cyan `256×256` brackets, flash toggle (`off ↔ torch`), gallery picker (`image_picker`), shutter button (`"Scan object"`), and tips modal sheet (concise framing guidance). Compress and save captured/selected photo locally via `LocalPhotoService`.
2. **Offline & Permission Pre-checks:** Check camera permission before initializing `CameraController` and check connectivity before navigating to `/analyzing`.
3. **Analyzing (`5. Analyzing`):** Send compressed JPEG bytes + `VisionAnalysisPrompt` to `gemini-4-hydrogen` (`FirebaseAI.googleAI()`) with `ThinkingLevel.low` and `AiModels.visionTimeout` (e.g., `30s`). Measure total elapsed time via `Stopwatch` and log `durationMs`. Emit real step transitions (`Identifying` → `Finding parts` → `Writing explanation`) and guard against late completions after `Cancel`.
4. **Low Confidence Routing:** If Gemini returns `ConfidenceLevel.low`, route to `Low confidence` state showing the **`Low`** amber badge (no percentage!) + `Retake photo` → `/camera`.
5. **Result (`6. Result`):** Render photo from `localPhotoPath`, **`High`** / **`Medium`** cyan badge (never `%`), subject category pill (both Light & Dark!), `Beginner | Advanced` segmented toggle, 4 horizontal tabs (`How it works`, `Parts` with all items in both themes, `Uses`, `Safety`), `Not this?` → retake, `Back` → `/camera` (later pops to caller). **Hide** `3D View`, `volume_up`, `Ask`, `Quiz`, and `Save` buttons until built!
6. **Zero fake data in `lib/`:** All UI displays live Gemini output; test fixtures go strictly into `test/fixtures/`.

#### Error States
- **Camera permission denied** → `EchoStateCard` with `Open settings` (`openAppSettings()`, re-checks on `resumed`).
- **Camera hardware init error / Gallery pick error** → clear error card with retry / gallery fallback.
- **Offline** → `EchoStateCard` (`You are offline`) with active `Check connection` re-probe.
- **AI timeout / rate-limit / App Check error / malformed JSON** → `EchoStateCard` (`Analysis timed out` / error) keeping the saved local photo so `Retry` re-runs Gemini **without** retaking!
- **Low confidence** → `Low confidence` state card (`Low` badge + framing tips + `Retake photo`).

#### Expected Output
- Real working Android pipeline: take photo or pick from gallery → compress & store locally → call `gemini-4-hydrogen` (low thinking, latency logged) → view real structured Result in Light & Dark modes, with all recovery states live.

#### Testing Criteria
- Unit tests (`mocktail` + `test/fixtures/`): `GeminiVisionService` JSON parsing (`high`/`medium`/`low`, malformed JSON, timeout, `durationMs` recorded), `AnalysisController` cancel/retry safety, `FailureMapper`, `ImageUtils`.
- Widget tests: `CameraScreen` (permission denied & error fallback), `AnalyzingScreen` (step updates & cancel), `ResultScreen` (Light & Dark parity, Beginner/Advanced switch, 4 tabs, hidden unbuilt buttons), all 4 `SystemStateScreen` variants.
- Manual Android device test: scan 3+ real lab/desk objects + 1 blurry photo, record real `gemini-4-hydrogen` response times, verify Airplane Mode offline guard & denied-permission recovery.

---

### Phase 4: Google Sign-In, Firestore, Security Rules, Home & Notebook

#### Files to Create or Modify
- **Firebase Rules & Config:**
  - `firestore.rules`, `firestore.indexes.json`
- **Auth (`lib/features/auth/`):**
  - `data/auth_repository.dart` *(Google Sign-In ONLY via `google_sign_in` + `firebase_auth`)*
  - `application/auth_controller.dart`
  - `presentation/sign_in_screen.dart` *(Google button only — no email/password, no Forgot?, no Create account)*
- **Data / Persistence:**
  - `lib/core/models/user_profile.dart`, `lib/core/models/notebook_entry.dart`
  - `lib/features/auth/data/user_profile_repository.dart` (`users/{uid}`)
  - `lib/features/notebook/data/scans_repository.dart` (`users/{uid}/scans/{scanId}` — **text fields + local `photoPath` only, NO Firebase Storage!**)
- **New Reusable Widgets (`lib/core/widgets/` — built strictly now):**
  - `echo_brand_mark.dart`, `echo_avatar.dart`, `echo_search_bar.dart`, `echo_chip.dart`, `echo_hero_card.dart`, `echo_progress_ring.dart`, `echo_object_card.dart`, `echo_bottom_nav_dock.dart`, `app_shell_scaffold.dart`
- **Screens:**
  - `lib/features/home/application/home_controller.dart`, `lib/features/home/presentation/home_screen.dart` *(Light & Dark)*
  - `lib/features/notebook/application/notebook_controller.dart`, `lib/features/notebook/presentation/notebook_screen.dart` *(Light & Dark)*
- **Modify:**
  - `lib/core/router/app_router.dart` + `lib/core/router/auth_redirect.dart` (`StatefulShellRoute.indexedStack` for `/home`, `/notebook` — hide `Quiz` & `Profile` nav tabs until Phases 5 & 6; start at `/sign-in` or `/home`).
  - `lib/features/analyzing/application/analysis_controller.dart` (persist completed scan text + `localPhotoPath` to Firestore; increment `scanCount` atomically).
  - `lib/features/result/presentation/result_screen.dart` (**un-hide `Save` button** toggling `isSavedToNotebook` + snackbar; `Back` pops to Home or Notebook).

#### Dependencies Required (`flutter pub add`)
```bash
flutter pub add firebase_auth google_sign_in cloud_firestore flutter_svg
```

#### Implementation Details
1. **Google Sign-In Only (`2. Sign In`):** Keep Stitch's brand header + elevated white card + `Continue with Google` button (official Google SVG). Seed `users/{uid}` in Firestore on first login without overwriting stats on returning logins.
2. **Firestore Schema (Spark plan, text only):**
   ```text
   users/{uid}
     - name, email, avatarUrl, scanCount, overallMasteryPct, streakDays, lastActiveDate
     - preferences: { theme: "light"|"dark" }
     - createdAt, updatedAt
     scans/{scanId}
       - title, category, subjectTag, confidenceLevel ("high"|"medium"|"low")
       - localPhotoPath (device-local path — never a Storage URL)
       - explanationBeginner, explanationAdvanced, keySpec { label, value }
       - parts [{ order, name, specBadge, description }], usesSummary, safetyNote
       - isSavedToNotebook, notesCount, masteryPct, nextReviewAt, scannedAt
   ```
   Enable Firestore offline persistence (`persistenceEnabled: true`, unlimited cache on Android).
3. **Security Rules (`firestore.rules`):**
   - Strictly `request.auth != null && request.auth.uid == uid` for `users/{uid}` and all subcollections (`scans`, later `messages` and `quizzes`).
   - Validate required fields and allowed types/sizes (e.g., `confidenceLevel in ['high', 'medium', 'low']`, string lengths).
   - Enable composite index for saved Notebook filtering + `scannedAt DESC`.
4. **Home (`3. Home`):** Live greeting from Google account display name, real search & category filter chips (`All`, `Machines`, `Electronics`, `Plants`, `Science`), `Scan an object` hero card → `/camera`, `Continue learning` ring card (shown **only** when at least 1 scan exists!), and `Recent scans` 2-col grid from Firestore (zero fake cards!).
5. **Notebook (`9. Notebook`):** Saved count from live Firestore query, working filter chips (`All`, `Machines`, `Electronics`, `Needs review`), mastery bars (updated after Phase 5 quizzes), `Revise today` card hidden until Phase 5 Quiz ships (or disabled/hidden cleanly — hide `Start` CTA until Phase 5!).
6. **Local Photo Missing Handling:** If a user opens a synced Firestore scan on a different device (or after clearing app data) where `localPhotoPath` does not exist on disk, render a clean neutral icon/surface placeholder without crashing.
7. **Unbuilt Tabs Hidden:** Bottom Nav Dock shows `Home`, `Camera FAB`, `Notebook` only during Phase 4 (adding `Quiz` in Phase 5 and `Profile` in Phase 6) — keeping the floating pill balanced.

#### Error States
- Google Sign-In cancelled (silent reset, no scary error), network failure, or Firebase Auth failure (inline error banner + retry).
- Firestore read/write error (retry card / snackbar); offline indicator banner when disconnected (cached Notebook still readable!).
- Empty Home (0 scans → calm prompt + `Scan an object`), Empty Search results (zero matches + `Clear search`), Empty Notebook (`12. States — Empty notebook`), and missing local photo placeholder.

#### Expected Output
- Authenticated Android app with strict Firestore rules, offline-cached real scan history, Home discovery, and Notebook saving — zero Firebase Storage and zero fake data.

#### Testing Criteria
- **Firestore rules tests** via Firebase Emulator Suite: cross-user read/write denied, unauthenticated access denied, malformed `confidenceLevel` rejected.
- Unit tests (`mocktail`): `AuthController`, `HomeController` (search + filter), `NotebookController` (filters + empty count), `ScansRepository` mapping.
- Widget tests: `SignInScreen` (Google-only, loading & error state), `HomeScreen` (empty, search-empty, populated, Light/Dark), `NotebookScreen` (empty, populated, missing local photo).
- Manual Android test: Google Sign-In → scan real object → save → kill app → Airplane Mode → relaunch → verify Home & Notebook render from cache with local photo.

---

### Phase 5: Ask AI & Quiz (On-Demand Generation)

#### Files to Create or Modify
- **Prompts (separate from UI):**
  - `lib/features/ask_ai/prompts/tutor_chat_prompt.dart` *(system prompt grounded in real `ScannedObject` + `ObjectPart[]`)*
  - `lib/features/quiz/prompts/quiz_generation_prompt.dart` *(structured JSON `Schema` for 5 MCQs)*
- **Models & Data:**
  - `lib/core/models/chat_message.dart`, `lib/core/models/quiz_models.dart`
  - `lib/features/ask_ai/data/gemini_chat_service.dart` *(multi-turn `gemini-4-hydrogen`, `ThinkingLevel.low`, `Stopwatch` timing)*
  - `lib/features/ask_ai/data/chat_repository.dart` (`users/{uid}/scans/{scanId}/messages/{msgId}`)
  - `lib/features/quiz/data/gemini_quiz_service.dart` *(`gemini-4-hydrogen`, `ThinkingLevel.low`, `Stopwatch` timing, generated ONLY on quiz open!)*
  - `lib/features/quiz/data/quiz_repository.dart` (`users/{uid}/quizzes/{quizId}` + updates `masteryPct`, `nextReviewAt`, `users/{uid}.overallMasteryPct`)
- **Controllers & UI:**
  - `lib/features/ask_ai/application/ask_ai_controller.dart`
  - `lib/features/ask_ai/presentation/ask_ai_screen.dart` + `widgets/chat_bubble.dart` + `widgets/chat_composer.dart` *(no `mic`, no `3D` button!)*
  - `lib/features/quiz/application/quiz_controller.dart`
  - `lib/features/quiz/presentation/quiz_screen.dart` + `widgets/quiz_option_tile.dart` + `widgets/quiz_score_view.dart` *(reuses `EchoStateCard`)*
- **Modify:**
  - `firestore.rules` (add `messages` and `quizzes` subcollection rules + validation).
  - `lib/core/router/app_router.dart` (add `/result/:scanId/ask-ai` and `/quiz` tab with optional `?scanId=`).
  - `lib/features/result/presentation/result_screen.dart` (**un-hide `Ask` and `Quiz` footer buttons**).
  - `lib/core/widgets/echo_bottom_nav_dock.dart` (**un-hide `Quiz` tab**).
  - `lib/features/notebook/presentation/notebook_screen.dart` (**un-hide `Revise today` → `Start`** driven by real `nextReviewAt` due entries).

#### Dependencies Required
- None new (reuses `firebase_ai`, `cloud_firestore`, `flutter_riverpod`, `go_router`, `connectivity_plus`).

#### Implementation Details
1. **Ask AI (`7. Ask AI`):**
   - Sticky context bar shows real object thumbnail (or placeholder if local photo missing), `"AI Lab Tutor"`, and object title. **`3D` icon hidden.**
   - Multi-turn Gemini chat seeded with the object's real structured explanation, specs, and parts; persisted in Firestore `messages`.
   - Text composer with `send` button (empty input ignored). **`mic` button hidden.**
   - Show typing indicator while awaiting Gemini and log elapsed response time (`Stopwatch`).
   - Optional suggestion chips generated cleanly from the object's real parts/concepts (or omitted until user interacts — **no** hardcoded motor-only prompts for non-motor scans!).
2. **Quiz (`8. Quiz` — Strictly On-Demand):**
   - **Never** generate quiz questions during `/analyzing`. Trigger `GeminiQuizService.generateQuiz(scan)` **only** when the user taps `Quiz` on Result, `Revise today` in Notebook, or selects a saved scan in Quiz tab.
   - If the user opens the `Quiz` tab from Bottom Nav with multiple saved scans and no `scanId`, show a simple picker list of their real saved scans (using `EchoObjectCard`); if 0 scans exist, show an empty state with `Scan an object`.
   - Present generated MCQs (`1 / 5` … `5 / 5`), progress bar, instant correct/wrong highlight, **dynamic** explanation matching that question, `Next question` button, and Score Summary persisting `masteryPct` & `nextReviewAt` to Firestore.

#### Error States
- **Ask AI:** Offline guard, empty-message validation, typing/loading indicator, timeout/API failure rendered as an inline retryable error bubble (preserving user's prompt).
- **Quiz:** Loading state while Gemini generates quiz, cancel/back safety (ignore late result), timeout/malformed-JSON/offline error card with `Retry`, and empty-state when user has no scanned objects yet.

#### Expected Output
- Fully live contextual AI tutoring and on-demand mastery quizzes persisted in Firestore, with zero canned responses or hardcoded questions in `lib/`.

#### Testing Criteria
- Unit tests (`mocktail` + `test/fixtures/`): `GeminiChatService`, `GeminiQuizService` schema validation & `Stopwatch` latency capture, `AskAiController`, `QuizController` (multi-Q progression, scoring, mastery update).
- Firestore rules emulator tests for `messages` and `quizzes`.
- Widget tests: `AskAiScreen` (loading, user/AI bubbles, inline retry, hidden `mic`/`3D`), `QuizScreen` (generating, answering right/wrong, dynamic explanation, `Next`, Score Summary, empty state).
- Manual Android test: ask 3 follow-up questions on a real scanned item, generate quiz on open, complete 5 questions, verify updated mastery bar in Notebook & response times logged.

---

### Phase 6: Onboarding, Profile, Dark Mode Check, Release Testing & Stitch Comparison

#### Files to Create or Modify
- **Onboarding (`lib/features/onboarding/`):**
  - `presentation/onboarding_screen.dart` *(3-slide `PageView`, `48dp` wrapped page dots, `Skip` / `Next` / `Get started`, persists `hasCompletedOnboarding` in `SharedPreferences`)*
- **Profile (`lib/features/profile/`):**
  - `presentation/profile_screen.dart` *(real Google avatar w/ initials fallback, name, real Firestore stats: `Scans`, `Mastery`, `Streak`, global stateful **`Dark theme`** switch, `Sign out` with confirmation dialog; **`Language` hidden**)*
- **Widgets added strictly here:** `EchoSwitch` (Material 3 styled toggle matching Stitch `48×28` pill geometry for `Dark theme` with accessible `Switch` semantics).
- **Modify:**
  - `lib/core/router/app_router.dart` + `auth_redirect.dart` (wire `/onboarding` for first launch & **un-hide `Profile` tab** in `EchoBottomNavDock` — full 4-tab + FAB shell complete!).
  - `lib/core/providers/theme_mode_provider.dart` (persist `themeMode` in `SharedPreferences` and mirror to `users/{uid}.preferences.theme`).
  - `android/app/build.gradle.kts` / ProGuard/R8 rules if required for release shrinking.
- **Verification Outputs:**
  - `test/golden/` (golden renders at `390×884`, `390×908`, `390×970`, `390×976` — Light & Dark).
  - `STITCH_PARITY_REPORT.md` (screen-by-screen pass/fail + approved deviations log).

#### Dependencies Required
- None new.

#### Implementation Details
1. **Onboarding (`1. Onboarding`):** Match Stitch gradient stage, `EchoClass` brand header, bottom rounded-top sheet, 3 slides, `Next` → `Get started`. Wrap page dots in `48dp` hit boxes. Confirm Slide 2 copy tweak (*"interactive 3D labels"*) during review.
2. **Profile (`11. Profile`):** Display live Google account info & Firestore metrics (`Scans`, `Mastery`, `Streak`). Toggle `Dark theme` globally across **every** screen immediately (fixes Stitch's one-way link trap). Hide Tamil `Language` row and handle `Privacy & camera data` per review decision. Add confirmation dialog before `Sign out`.
3. **Full Dark Mode Audit:** Verify **all 11 v1 screens** (`Onboarding`, `Sign In`, `Home`, `Camera`, `Analyzing`, `Result`, `Ask AI`, `Quiz`, `Notebook`, `Profile`, `States`) in Dark Mode (`#0B0D24`, `#161A3A`, `#9B85FF`, `#2C3366`, zero `#000000`, `Result (Dark)` parity fixed).
4. **Release Testing (Android):**
   - Register **Play Integrity** App Check provider + release keystore SHA-1/SHA-256 in Firebase Console (for Google Sign-In & App Check in release builds!).
   - Build `flutter build apk --release` and `flutter build appbundle --release`.
   - Test on a physical Android phone: fresh install → Onboarding → Google Sign-In → Camera/Gallery → Gemini latency measurement (verify `ThinkingLevel.low` speed!) → Result → Save → Ask AI → On-demand Quiz → Notebook offline after kill/relaunch → Dark Mode toggle across all screens → Sign Out.
   - Profile with Flutter DevTools (frame drops, camera disposal/memory leaks, APK size).
5. **Stitch Comparison (`STITCH_PARITY_REPORT.md`):**
   - Render each downloaded Stitch HTML screen at `390px` width side-by-side with Flutter golden captures.
   - Verify palette, `Plus Jakarta Sans` scale/weights, `tabular-nums`, radii (`24px` cards, `28px` sheets, `9999px` pills), light shadows vs dark borders, `FILL=1` active nav icons, glassmorphism placement, and every approved deviation listed in Section 3.

#### Error States
- Missing/offline Google avatar photo → clean initials/icon fallback.
- Sign Out failure → inline snackbar error keeping user safely in session.
- Preferences write failure → non-blocking fallback keeping in-memory theme working.
- First-launch offline after Onboarding → `Sign In` shows calm network error on Google tap.

#### Expected Output
- Complete, release-ready Android v1 APK/AAB, full Light & Dark parity, passing test/golden suite, and signed-off `STITCH_PARITY_REPORT.md`.

#### Testing Criteria
- `flutter analyze` → `No issues found!`.
- `flutter test` (unit, widget, golden) → 100% pass.
- `flutter build apk --release` & `flutter build appbundle --release` succeed cleanly.
- Physical Android release build passes end-to-end smoke test including Play Integrity App Check & Google Sign-In.
- All 11 v1 screens marked **PASS** or **PASS — Approved Deviation** in `STITCH_PARITY_REPORT.md`.

---

## 6. Later (Deferred After v1 Ships)

Explicitly excluded from Phases 1–6 (do not add packages or show active UI buttons until scheduled):

1. **Interactive 3D Viewer (`10. 3D Viewer`):** `model_viewer_plus` + `.glb` assets + 3D part-pin hotspots + re-enabling `3D View` buttons on `Result` and `Ask AI`.
2. **Augmented Reality:** Android **ARCore Scene Viewer** launched from `View in AR`.
3. **Voice Input & Output:** `speech_to_text` (re-enabling `mic` button on `Ask AI`) and `flutter_tts` (re-enabling `volume_up` read-aloud button on `Result`).
4. **Tamil (`தமிழ்`) Localization:** `flutter_localizations`, `intl`, `app_ta.arb`, `Noto Sans Tamil` fallback, Tamil Gemini prompt output, and re-enabling `Language` row on `Profile`.
5. **Firebase Analytics:** `firebase_analytics` screen/event tracking (`scan_completed`, `quiz_completed`, etc.).
6. **Optional Cloud Photo Sync / Multi-Device Images:** Revisit only if upgrading off Firebase Spark plan (or using an alternative image host).
7. **Deferred Secondary UX Flows:** `Privacy & camera data` dedicated policy screen, `Edit Profile`, personal Notebook notes editor, `"Not this?"` misidentification candidate picker, and any future iOS port.

---

## 7. Open Confirmations Before Phase 1 Starts

Please confirm these 3 small items so we stay 100% aligned with Stitch before scaffolding Phase 1:

1. **Hero Card Gradient (`Home` & `Notebook`):** Keep Stitch's flat `#6C4CF1` or switch to the `#6C4CF1 → #2F6BFF` gradient used on the logo/FAB?
2. **`Privacy & camera data` row (`Profile`):** Hide it in v1 (matching unbuilt-feature rule), or display a concise modal stating photos stay on-device and images sent for analysis go to Gemini?
3. **Onboarding Slide 2 copy (`"interactive 3D labels"`):** Trim the 3D mention for v1, or keep Stitch text verbatim?
