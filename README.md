# Gorbho

A cross-platform Flutter maternal health & delivery-plan companion app featuring a calm, light-and-dark adaptive experience for pregnancy tracking, vitals logging, birth preparation, and explainable C-section vs. normal delivery second-opinion guidance.

> **Project status:** Complete interactive end-to-end Flutter application (`24` Dart modules, `0` analyzer issues, passing unit & widget test suite). Runs with live in-memory session state (`AppState`) and an interpretable clinical scoring engine (`DeliveryPredictionEngine`), ready for cloud auth, persistent storage, and trained ML model weight integration.  
> See [Progress.md](Progress.md) for the full module-by-module implementation log and [known_issues.md](known_issues.md) for remaining production & platform items.

---

## Features

- **Animated Splash & Privacy Intro** — Radial violet splash with overshoot scale animation, wordmark reveal, `Hero` logo transition, and animated protective orbital aura screen.
- **4-Step Pre-Login Onboarding** — Multi-select maternal goals, birth-year wheel (`1965–2012`), height wheel (`cm` / `ft-in`), and decimal weight wheel (`kg` / `lbs`) forwarding `OnboardingData` directly into account creation.
- **Complete Auth Flow** — Log in, Sign up, Google / Facebook / Apple sign-in transitions, **Forgot Password** recovery flow (request + inbox confirmation), and **Privacy & Medical Notice** screen.
- **5-Tab Post-Auth Experience (`MainShellScreen`)**:
  1. **Home Dashboard** — Pregnancy week milestone card (`Week X of 40`), live **Delivery Plan Second Opinion** summary bar, 2×2 vitals/BMI/kick snapshot grid (with one-tap `+1` kick counter), daily mood check-in, and birth-checklist shortcut.
  2. **Delivery Plan Check (ML Assessment & Report)** — Pre-filled maternal baseline + live vitals sync, parity & prior C-section history, systolic/diastolic BP, fasting blood sugar, fetal presentation, and clinical risk factors → generates an explainable **Delivery Plan Outlook** report (`Normal Delivery %` vs. `C-Section Fit %`, contributing factors, and tailored questions for your OB-GYN).
  3. **Vitals & Health Tracker** — Log and track **Blood Pressure**, **Blood Sugar** (`Fasting` / `Post-meal`), **Weight & BMI** weekly progression (with `Metric` / `Imperial` toggle), and a circular **10-Kick Counter**.
  4. **Prep & Care** — Delivery readiness progress bar, categorized checklists (`Birth Plan`, `Hospital Bag`, `Baby Essentials`) with custom item creation, and 4 illustrated maternal care guides.
  5. **Profile & Preferences** — Edit maternal profile & pregnancy week, customize active goals, switch `Metric` / `Imperial` units, toggle `System` / `Light` / `Dark` theme mode live, revisit onboarding, or log out.

---

## App Flow

```mermaid
flowchart LR
    Splash["SplashScreen"] --> Privacy["PrivacyScreen"]
    Privacy -->|"Next"| Goals["Goals (1/4)"]
    Privacy -->|"Log in"| Login["LoginScreen"]
    Goals --> Birth["Birth Year (2/4)"]
    Birth --> Height["Height (3/4)"]
    Height --> Weight["Weight (4/4)"]
    Weight --> Signup["SignupScreen"]
    Login <--> Signup
    Login --> Forgot["ForgotPasswordScreen"]
    Login --> Shell["MainShellScreen"]
    Signup --> Shell
    Shell --> Home["Home"]
    Shell --> Delivery["Delivery Check"]
    Shell --> Vitals["Vitals"]
    Shell --> Care["Prep & Care"]
    Shell --> Profile["Profile"]
    Delivery --> Report["DeliveryResultScreen"]
    Home --> Report
```

---

## Project Structure

```text
Gorbho/
├── assets/
│   └── images/
│       ├── Gorbho_Logo2.png               # Primary brand emblem
│       ├── Gorbho_English_Font.png        # English wordmark
│       ├── Gorbho_Bangla_Font.png         # Bangla wordmark (staged for l10n)
│       ├── Gorbho.png                     # Full emblem (staged)
│       ├── google_logo.png
│       ├── facebook_logo.png
│       └── goals/                         # 7 maternal goal illustrations (256x256 PNG)
├── lib/
│   ├── main.dart                          # App root & reactive ThemeMode binding
│   ├── models/
│   │   ├── app_state.dart                 # Reactive session, vitals, checklist & profile store
│   │   ├── delivery_assessment.dart       # Obstetric ML input/output models & scoring engine
│   │   └── onboarding_data.dart           # Pre-login onboarding answers
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── privacy_screen.dart
│   │   ├── privacy_notice_screen.dart     # Full privacy & clinical disclaimer page
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── forgot_password_screen.dart    # Password reset request & confirmation flow
│   │   ├── onboarding/
│   │   │   ├── goals_screen.dart
│   │   │   ├── birth_year_screen.dart
│   │   │   ├── height_screen.dart
│   │   │   └── weight_screen.dart
│   │   └── main/
│   │       ├── main_shell_screen.dart     # 5-tab adaptive bottom navigation shell
│   │       ├── home_screen.dart           # Pregnancy & delivery overview dashboard
│   │       ├── delivery_assessment_screen.dart
│   │       ├── delivery_result_screen.dart
│   │       ├── vitals_tracker_screen.dart
│   │       ├── birth_prep_screen.dart
│   │       └── profile_screen.dart
│   ├── theme/
│   │   └── app_theme.dart                 # AppColors, AppPalette, AppTheme (Light + Dark)
│   └── widgets/
│       ├── minimal_eye_icon.dart          # CustomPainter password-visibility icon
│       └── onboarding_chrome.dart         # Top bar, Next pill, UnitTogglePill, transitions
├── test/
│   └── widget_test.dart                   # Unit + widget tests for ML engine, onboarding & tabs
├── pubspec.yaml
├── Progress.md
└── known_issues.md
```

---

## Tech Stack & Brand Palette

- **Framework:** Flutter (Material 3, `flutter >= 3.38.4`, verified on `3.41.9`)
- **Language:** Dart (`^3.11.4`, verified on `3.11.5`)
- **Typography:** `google_fonts: ^8.2.1` (`Outfit` headings/readouts & `Inter` body/controls)
- **Linting:** `flutter_lints: ^6.0.0` (`flutter analyze` → `0` issues)

| Role | Light | Dark |
| :--- | :--- | :--- |
| Background | `#FFFFFF` | `#131019` |
| Surface | `#FFFFFF` | `#1D1826` |
| Soft Surface | `#F3EFF8` | `#262032` |
| Field Fill | `#F8F6FC` | `#1F1A29` |
| Border | `#E7E2F0` | `#342C44` |
| Brand Purple | `#A783D4` | `#B492DF` |
| Link Purple | `#926CC2` | `#C4A8EA` |
| Text Primary | `#1A1625` | `#F5F2FA` |
| Text Secondary | `#6B6578` | `#A8A0B5` |

---

## Getting Started

### Prerequisites
- Flutter SDK `>=3.38.4` / Dart `>=3.11.4`
- Platform SDK for your target (Android Studio / Xcode / Visual Studio / Chrome)

### Run the App

```bash
git clone https://github.com/AfnanAnikk/Gorbho.git
cd Gorbho
flutter pub get
flutter run
```

### Run Static Analysis & Tests

```bash
flutter analyze
flutter test
```

---

## Documentation

- [Progress.md](Progress.md) — Detailed log of all 24 Dart modules, navigation flow, git history, and roadmap.
- [known_issues.md](known_issues.md) — Remaining production, asset-optimization, platform-permission, and backend/ML integration items.

---

## Medical Notice

Gorbho provides **educational, non-clinical decision support** to help expectant mothers track maternal health metrics and prepare informed questions for their obstetrician or midwife. Delivery-plan estimates do **not** constitute medical diagnosis or replace professional obstetric care.
