<div align="center">

<h1>EchoClass</h1>

<p><strong>Point. Scan. Understand.</strong></p>

<p>
  A calm, futuristic Material 3 Android learning companion built with Flutter, Riverpod, GoRouter, and Firebase AI Logic (Gemini) for engineering and diploma students.
</p>

<p>
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Platform Android" />
  <img src="https://img.shields.io/badge/Flutter-3.41.6-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.41.6" />
  <img src="https://img.shields.io/badge/Material_3-Design_System-6C4CF1?style=for-the-badge" alt="Material 3" />
  <img src="https://img.shields.io/badge/Firebase-Spark_Free_Plan-FFCA28?style=for-the-badge&logo=firebase&logoColor=14163A" alt="Firebase Spark Plan" />
  <img src="https://img.shields.io/badge/AI-gemini--4--hydrogen-22D3EE?style=for-the-badge&logoColor=14163A" alt="Gemini 4 Hydrogen" />
</p>

<p>
  <a href="#-preview">Preview</a> •
  <a href="#-features--roadmap">Roadmap</a> •
  <a href="#-design-system">Design System</a> •
  <a href="#-architecture">Architecture</a> •
  <a href="#-getting-started">Getting Started</a> •
  <a href="#-documentation">Docs</a>
</p>

</div>

---

## ✨ What is EchoClass?

**EchoClass** helps engineering and diploma students point their phone camera at real-world lab equipment, motors, circuits, and apparatus to learn how they work in seconds — featuring structured explanations, interactive follow-up AI tutoring, on-demand mastery quizzes, and a personal offline-readable revision notebook.

Designed in **Google Stitch** (`DESIGN_V2`, 15 mobile screens) and built cleanly with a strict, zero-mock engineering workflow.

---

## 📱 Preview

<div align="center">

<table>
  <tr>
    <th align="center">Dashboard — Light Mode (<code>390×970</code>)</th>
    <th align="center">Dashboard — Dark Mode (<code>390×976</code>)</th>
  </tr>
  <tr>
    <td align="center">
      <img src="test/golden/goldens/home_light_390x970.png" width="290" alt="EchoClass Dashboard Light Mode" />
    </td>
    <td align="center">
      <img src="test/golden/goldens/home_dark_390x976.png" width="290" alt="EchoClass Dashboard Dark Mode" />
    </td>
  </tr>
</table>

<sub>
  Rendered from Flutter golden tests using isolated test fixtures (<code>test/fixtures/</code>) and verified side-by-side against the original Google Stitch HTML exports. No fake data lives inside <code>lib/</code>.
</sub>

</div>

---

## 🗺️ Features & Roadmap

### Current Status (Android v1 — Spark Free Plan)

| Phase | Scope | Status |
| :--- | :--- | :---: |
| **Phase 1** | Android scaffold, Firebase Core bootstrap, App Check debug provider, single `AiModels` config, `PrefsService`, `BootstrapErrorApp`, unit/widget tests | ✅ Done *(awaiting your `google-services.json`)* |
| **Dashboard UI** | Full Stitch **Home (Light & Dark)** tokens, reusable widgets (`EchoAvatar`, `EchoSearchBar`, `EchoChip`, `EchoHeroCard`, `EchoProgressRing`, `EchoObjectCard`, `EchoBottomNavDock`), live search/filter Riverpod state, golden verification | ✅ Done |
| **Phase 2** | Remaining theme & UI primitives for **Camera**, **Analyzing**, and **Result** | ⏳ Next |
| **Phase 3** | Real end-to-end flow: Camera/Gallery → local compression → `gemini-4-hydrogen` → Result, with permission-denied, offline, timeout & low-confidence states | 📋 Planned |
| **Phase 4** | **Google Sign-In only**, Cloud Firestore (+ offline cache & security rules), live Home & Notebook | 📋 Planned |
| **Phase 5** | **Ask AI** multi-turn lab tutor + **on-demand Quiz** generation | 📋 Planned |
| **Phase 6** | **Onboarding**, **Profile**, full dark mode audit, Play Integrity release testing & Stitch parity report | 📋 Planned |

### Deferred to "Later" (After v1)

- Interactive **3D Viewer** (`model_viewer_plus`) & **ARCore Scene Viewer**
- **Voice input / output** (`speech_to_text` & `flutter_tts`)
- **Tamil (`தமிழ்`)** localization
- **Firebase Analytics** event tracking
- Cloud photo backup / multi-device images *(currently kept on-device to stay on Firebase Spark free plan)*

---

## 🎨 Design System

EchoClass preserves the original Stitch **Material 3** aesthetic — calm lavender surfaces in Light Mode, midnight navy surfaces in Dark Mode (never pure `#000000`), electric violet primaries, and cyan strictly reserved for AI and camera highlights paired with dark navy ink.

<p>
  <img src="https://img.shields.io/badge/Light_Canvas-%23F5F3FF-F5F3FF?style=flat-square&labelColor=14163A" alt="#F5F3FF" />
  <img src="https://img.shields.io/badge/Primary-%236C4CF1-6C4CF1?style=flat-square&labelColor=14163A" alt="#6C4CF1" />
  <img src="https://img.shields.io/badge/Dark_Canvas-%230B0D24-0B0D24?style=flat-square&labelColor=2C3366" alt="#0B0D24" />
  <img src="https://img.shields.io/badge/Dark_Primary-%239B85FF-9B85FF?style=flat-square&labelColor=0B0D24" alt="#9B85FF" />
  <img src="https://img.shields.io/badge/AI_Accent-%2322D3EE-22D3EE?style=flat-square&labelColor=14163A" alt="#22D3EE" />
  <img src="https://img.shields.io/badge/Success-%2316A34A-16A34A?style=flat-square&labelColor=14163A" alt="#16A34A" />
  <img src="https://img.shields.io/badge/Warning-%23F59E0B-F59E0B?style=flat-square&labelColor=14163A" alt="#F59E0B" />
  <img src="https://img.shields.io/badge/Error-%23DC2626-DC2626?style=flat-square&labelColor=14163A" alt="#DC2626" />
</p>

- **Typography:** `Plus Jakarta Sans` (`400` / `600` / `700` bundled offline in `assets/fonts/`) with `tabular-nums` for scores, percentages, and engineering specs.
- **Icons:** `Material Symbols Outlined` (`FILL=1` on active bottom navigation tabs).
- **Shape Language:** `24px` primary cards, `16px` media thumbnails, `28px` bottom sheets, and `9999px` pill buttons, inputs, chips, and floating navigation dock.
- **Ergonomics:** `48dp` minimum touch targets and fluid sizing tested across `320×640`, `360×780`, `390×970`, `412×915`, and `430×932` Android viewports.

---

## 🛠️ Tech Stack & Engineering Rules

| Layer | Technology |
| :--- | :--- |
| **Frontend** | Flutter & Dart (**Android only**, Material 3) |
| **State Management** | Riverpod (`flutter_riverpod`) |
| **Navigation** | GoRouter (`go_router`) |
| **AI Engine** | `gemini-4-hydrogen` via **Firebase AI Logic** (Gemini Developer API, `ThinkingLevel.low`) |
| **Authentication** | Firebase Auth (**Google Sign-In only** — planned Phase 4) |
| **Database** | Cloud Firestore with offline persistence (text data only — planned Phase 4) |
| **Local Storage** | On-device photos (`path_provider`) + preferences (`shared_preferences`) |
| **Security** | Firebase App Check (Debug provider in dev, Play Integrity in release) |
| **Typography & Icons** | `google_fonts` (static TTFs bundled offline) & `material_symbols_icons` |
| **Testing** | `flutter_test`, `mocktail`, golden comparisons |

### Guardrails Enforced
- **Single AI Config:** `lib/core/constants/ai_models.dart` is the only place `gemini-4-hydrogen`, `ThinkingLevel.low`, and timeouts live.
- **Honest Confidence Labels:** AI match confidence is displayed as **`High`**, **`Medium`**, or **`Low`** — never fabricated percentages.
- **Isolated Prompts:** Gemini prompts and JSON schemas live outside UI widgets under `lib/features/*/prompts/`.
- **On-Demand Quizzes:** Quiz questions are generated only when the user opens a quiz.
- **Zero Fake Data in `lib/`:** All fixtures and sample images live strictly under `test/fixtures/`.

---

## 🏗️ Architecture

```mermaid
flowchart LR
    UI["Presentation (Screens & Echo Widgets)"] --> CTRL["Application (Riverpod Controllers)"]
    CTRL --> DATA["Data & Services (Firebase, AI Logic, Prefs)"]
    DATA --> EXT["Cloud & Device (Gemini, Firestore, App Check)"]
```

```text
EchoClass/
├── android/                     # Android Gradle project (minSdk 24, Kotlin 2.4.0)
├── assets/
│   ├── fonts/                   # Bundled static Plus Jakarta Sans (400/600/700)
│   └── images/                  # Optimized static Onboarding hero image
├── lib/
│   ├── main.dart                # Real Firebase + App Check + error-handler bootstrap
│   ├── app.dart                 # MaterialApp.router (Light/Dark M3 theme)
│   ├── core/
│   │   ├── constants/           # ai_models.dart, app_assets.dart, app_categories.dart
│   │   ├── providers/           # firebase_providers.dart
│   │   ├── services/            # prefs_service.dart
│   │   ├── theme/               # Colors, typography, radii, spacing, shadows, motion
│   │   └── widgets/             # Reusable Echo* components & BootstrapErrorApp
│   └── features/
│       └── home/                # Dashboard (domain, application, presentation)
└── test/
    ├── fixtures/                # Test-only Stitch images & models (never imported in lib/)
    ├── golden/                  # Light & Dark Dashboard golden PNGs
    ├── unit/                    # Controller, AI config & PrefsService tests
    └── widget/                  # Bootstrap, Dashboard & multi-screen overflow tests
```

---

## 🚀 Getting Started

### Prerequisites
- **Flutter** (`stable`, verified with `3.41.6` / Dart `3.11.4`)
- **Android SDK** with JDK 17 and licenses accepted
- A **Firebase project** on the **Spark (free) plan**

### 1. Install Dependencies

```powershell
flutter doctor --android-licenses
flutter pub get
```

### 2. Connect Your Firebase Project

1. In [Firebase Console](https://console.firebase.google.com/), add an **Android app** with package name `com.echoclass.echoclass` *(or rename `applicationId` first if you prefer a custom domain)*.
2. Enable **Build → AI Logic → Gemini Developer API**.
3. Place your downloaded **`google-services.json`** in `android/app/google-services.json` **or** run:
   ```powershell
   flutterfire configure --platforms=android
   ```
4. Register the App Check debug secret from `adb logcat` under **Build → App Check → Apps → Manage debug tokens**.

> Without a real `google-services.json`, the app intentionally renders **`BootstrapErrorApp`** with a **Retry** button rather than mocking Firebase.

### 3. Run, Analyze & Test

```powershell
# Static analysis (strict casts, inference, raw types)
flutter analyze

# Run unit, widget, responsive & golden tests
flutter test

# Refresh Dashboard golden screenshots after intentional UI changes
flutter test --update-goldens test/golden/home_golden_test.dart

# Build Android debug APK
flutter build apk --debug

# Run on a connected Android phone or emulator
flutter run
```

> **Windows Note:** `android/gradle.properties` sets `kotlin.incremental=false` to avoid Kotlin daemon crashes when Flutter's pub cache (`C:\`) and this repository (`S:\`) live on different drives.

---

## ✅ Current Verification Snapshot

| Check | Result |
| :--- | :--- |
| `flutter analyze` | `No issues found!` |
| `flutter test` | `22 / 22 passed` (unit, widget, `320px–430px` overflow & Light/Dark goldens) |
| `flutter build apk --debug` | `Built build\app\outputs\flutter-apk\app-debug.apk` |
| Stitch Visual Parity | Verified side-by-side against `3. Home (Light)` & `3b. Home (Dark)` HTML renders |

---

## 📚 Documentation

| Document | Description |
| :--- | :--- |
| [DESIGN.md](DESIGN.md) | Complete color palette, WCAG contrast audit, typography scale, spacing, radii, shadows, motion, and Stitch drift audit |
| [SCREEN_FLOW.md](SCREEN_FLOW.md) | All 15 Stitch screens, Mermaid navigation diagrams, link table, per-screen specs, and gap register |
| [COMPONENTS.md](COMPONENTS.md) | Design system manifest audit, reusable component specs, 43-icon matrix, and reuse priorities |
| [PROJECT_REQUIREMENTS.md](PROJECT_REQUIREMENTS.md) | Scope boundaries, functional/non-functional requirements, UI data entities, and open decisions |
| [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) | Revised 6-phase Android-only Spark-plan implementation roadmap, AI rules, and Stitch deviations |

---

## 📄 License

Private / educational project — not yet licensed for public redistribution.
