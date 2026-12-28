# Gorbho — Project Progress

> **Last updated:** December 28, 2026  
> **Repository:** `https://github.com/AfnanAnikk/Gorbho.git` (`main`)  
> **Base commit:** `f510211` + complete post-auth pages & interactive session state  
> **App version:** `1.0.0+1` (`pubspec.yaml`)  
> **Current stage:** End-to-end interactive UI & clinical second-opinion application (`Splash → Privacy → 4-step Onboarding → Auth / Forgot Password → 5-Tab Main App + Explainable Delivery Plan Report`). Verified with `flutter analyze` (`0 issues`) and `flutter test` (`All tests passed`).

---

## 1. Executive Snapshot

| Metric | Current State |
| :--- | :--- |
| Dart source files (`lib/`) | 24 files / 11,237 lines |
| Test files (`test/`) | 1 file / 145 lines (`3/3` tests passing) |
| Static analysis (`flutter analyze`) | **0 issues found** |
| Bundled image assets (`assets/`) | 13 PNG files / 15.66 MB (11 active, 2 staged/unused) |
| Screens & shells implemented | 16 screens + bottom-navigation shell (`MainShellScreen`) |
| State & ML scoring models | `OnboardingData`, `AppState` (`ChangeNotifier`), `DeliveryPredictionEngine` |
| Theme support | Light + Dark (`AppTheme.lightTheme` / `darkTheme`, unchanged palette + live System/Light/Dark switcher in Profile) |
| Platforms scaffolded | Android, iOS, macOS (`390×844` centered), Web, Linux, Windows |
| Toolchain verified | Flutter `3.41.9` (`stable`), Dart `3.11.5` |

### Completion Status by Area

| Area | Status | Notes |
| :--- | :--- | :--- |
| Brand theme & Light/Dark palette | Done | `lib/theme/app_theme.dart` preserved untouched (`AppColors`, `AppPalette`, `AppTheme`) |
| Splash & Privacy intro screens | Done | Animated radial violet splash + orbital protective aura privacy screen |
| 4-Step Pre-Login Onboarding | Done | Goals, Birth Year, Height, Weight — forwards `OnboardingData` cleanly into Auth |
| Log in, Sign up & Social sign-in flows | Done (Interactive UI state) | Validates & carries `OnboardingData` into `AppState` and `MainShellScreen` |
| Forgot Password & Privacy/Medical Notice | Done | `ForgotPasswordScreen` (request + inbox confirmation) & `PrivacyNoticeScreen` |
| 5-Tab Main Navigation Shell | Done | `MainShellScreen` (`Home`, `Delivery`, `Vitals`, `Care`, `Profile`) via `IndexedStack` |
| Home / Pregnancy Dashboard | Done | Week progress (`X of 40`), live Delivery Plan summary card, 2×2 vitals grid, kick quick-log, daily mood check-in |
| Delivery Plan ML Assessment & Outlook Report | Done | Standard obstetric ML inputs + `DeliveryPredictionEngine` + explainable `DeliveryResultScreen` |
| Vitals & Health Tracker | Done | Blood pressure, blood sugar, weight/BMI progression chart, and 10-kick counter with bottom-sheet logging |
| Birth Prep & Maternal Care | Done | Delivery readiness bar, interactive Birth Plan / Hospital Bag / Baby checklists, custom item sheet, 4 illustrated care guides |
| Profile & Preferences | Done | Maternal baseline editor, active onboarding goals customizer, Metric/Imperial toggle, System/Light/Dark mode, sign-out |
| Automated unit & widget tests | Done | `test/widget_test.dart` passes (`DeliveryPredictionEngine`, onboarding flow, Forgot Password, 5-tab navigation, Delivery report) |
| Cloud backend / OAuth SDK / Device DB | Planned | Currently runs on interactive in-memory `AppState`; ready for Firebase/Supabase/SQLite hookup |
| Trained dataset weights (TFLite / API) | Planned | Currently uses interpretable logistic obstetric scoring (`DeliveryPredictionEngine`); ready to swap in trained weights |
| Bangla localization & asset compression | Planned | `Gorbho_Bangla_Font.png` staged; large PNG trimming and ARB localization pending |

---

## 2. Git History & Milestone Timeline

| Milestone | Date (`+0600`) | Summary |
| :--- | :--- | :--- |
| `37eba70` | 2026-12-27 14:14 | `first commit` — Initial repository & placeholder `README.md`. |
| `6d8870b` | 2026-12-27 14:15 | `Designing Landing Page` — 6-platform Flutter scaffold, initial theme, splash, privacy, and login screens. |
| `fc6f9f6` | 2026-12-27 16:50 | `Updated Splash Screen, Logo and Privacy Screen. Login Needs Fixing` — Added brand logos/wordmarks, `google_fonts`, and CocoaPods configs. |
| `f510211` | 2026-12-28 18:09 | `Updated UI. Added data collection pages and updated login/signup page. Added Dark Mode Support` — Added `AppPalette` light/dark tokens, 4 onboarding screens, separated `SignupScreen`, custom `MinimalEyeIcon`, goal assets, and macOS mobile-sized window. |
| **Working tree** | 2026-12-28 20:14 | **Completed all remaining pages & live state** — Added `AppState`, `DeliveryPredictionEngine`, `ForgotPasswordScreen`, `PrivacyNoticeScreen`, `MainShellScreen`, `HomeScreen`, `DeliveryAssessmentScreen`, `DeliveryResultScreen`, `VitalsTrackerScreen`, `BirthPrepScreen`, and `ProfileScreen`; wired `WeightScreen → SignupScreen(data)` & auth transitions; achieved `0` analyzer issues and passing test suite. |

---

## 3. Complete End-to-End Navigation Flow

```mermaid
flowchart LR
    Splash["SplashScreen"] --> Privacy["PrivacyScreen"]
    Privacy -->|"Next"| Goals["GoalsScreen (1/4)"]
    Privacy -->|"Log in"| Login["LoginScreen"]
    Goals --> Birth["BirthYearScreen (2/4)"]
    Birth --> Height["HeightScreen (3/4)"]
    Height --> Weight["WeightScreen (4/4)"]
    Weight -->|"Forwards OnboardingData"| Signup["SignupScreen"]
    Login <-->|"Preserves OnboardingData"| Signup
    Login --> Forgot["ForgotPasswordScreen"]
    Login -->|"Email / Social"| Shell["MainShellScreen (5 Tabs)"]
    Signup -->|"Email / Social"| Shell
    Shell --> Home["1. HomeScreen"]
    Shell --> Assess["2. DeliveryAssessmentScreen"]
    Shell --> Vitals["3. VitalsTrackerScreen"]
    Shell --> Prep["4. BirthPrepScreen"]
    Shell --> Profile["5. ProfileScreen"]
    Home -->|"View report"| Result["DeliveryResultScreen"]
    Assess -->|"Evaluate"| Result
    Profile --> Notice["PrivacyNoticeScreen"]
```

---

## 4. Module-by-Module Implementation Inventory

### 4.1 Entry Point, Theme & Shared Widgets
- **[lib/main.dart](lib/main.dart)** (31 lines) — Wraps `MaterialApp` in a `ListenableBuilder` bound to `AppState.instance` so `AppTheme.lightTheme`, `AppTheme.darkTheme`, and `themeMode` update live across the entire app.
- **[lib/theme/app_theme.dart](lib/theme/app_theme.dart)** (123 lines, **untouched**) — `AppColors`, `AppPalette` (`light` and `dark`), and Material 3 `AppTheme`.
- **[lib/widgets/minimal_eye_icon.dart](lib/widgets/minimal_eye_icon.dart)** (95 lines) — Custom line-art `CustomPainter` password visibility icon.
- **[lib/widgets/onboarding_chrome.dart](lib/widgets/onboarding_chrome.dart)** (273 lines) — `OnboardingTopBar`, `OnboardingNextButton`, `UnitTogglePill`, and `buildOnboardingRoute`.

### 4.2 Models & Clinical Second-Opinion Engine
- **[lib/models/onboarding_data.dart](lib/models/onboarding_data.dart)** (16 lines) — Pre-login onboarding container (`goals`, `birthYear`, `heightCm`, `weightKg`, `useMetric`).
- **[lib/models/delivery_assessment.dart](lib/models/delivery_assessment.dart)** (482 lines) — Defines `FetalPresentation` (`cephalic`, `breech`, `transverse`), `DeliveryOutlookTier`, `kClinicalRiskFactors` (placenta previa, multiple pregnancy, gestational diabetes, preeclampsia/HTN, fetal distress/macrosomia, pelvic/labor arrest history), `DeliveryAssessmentInput`, `DeliveryPredictionResult`, and `DeliveryPredictionEngine` (computes Normal vs. C-section probability split, ranked protective/attention factors, and tailored OB-GYN questions).
- **[lib/models/app_state.dart](lib/models/app_state.dart)** (568 lines) — Reactive `ChangeNotifier` singleton storing authenticated profile, `OnboardingData`, gestational week, obstetric history, BP logs, blood sugar logs, weekly weight logs, daily kick counter, mood check-in, categorized birth-prep checklist items, `ThemeMode`, unit formatting helpers, and the latest `DeliveryPredictionResult`.

### 4.3 Pre-Login, Onboarding & Auth Screens
- **[lib/screens/splash_screen.dart](lib/screens/splash_screen.dart)** (192 lines) — Animated violet radial gradient splash with scale overshoot, wordmark reveal, `Hero` logo, and tap-to-skip.
- **[lib/screens/privacy_screen.dart](lib/screens/privacy_screen.dart)** (500 lines) — Breathing radial aura, counter-rotating orbital arcs, floating logo badge, and direct `'Log in'` / `'Next'` actions.
- **[lib/screens/onboarding/goals_screen.dart](lib/screens/onboarding/goals_screen.dart)** (427 lines) — Featured delivery-plan second-opinion card + 6 maternal health goal cards.
- **[lib/screens/onboarding/birth_year_screen.dart](lib/screens/onboarding/birth_year_screen.dart)** (197 lines) — Vertical wheel picker (`1965–2012`) anchored on `'Select'`.
- **[lib/screens/onboarding/height_screen.dart](lib/screens/onboarding/height_screen.dart)** (372 lines) — Metric (`cm`) / Imperial (`ft`/`in`) toggle + bottom wheel sheet.
- **[lib/screens/onboarding/weight_screen.dart](lib/screens/onboarding/weight_screen.dart)** (315 lines) — Metric (`kg`) / Imperial (`lbs`) toggle + dual-wheel decimal picker; forwards `OnboardingData` into `SignupScreen`.
- **[lib/screens/login_screen.dart](lib/screens/login_screen.dart)** (712 lines) — Email/password validation, Google/Facebook/Apple sign-in, `'Remember me'`, `'Forgot password?'` navigation, `'Sign up'` switch preserving `OnboardingData`, and tappable privacy footer.
- **[lib/screens/signup_screen.dart](lib/screens/signup_screen.dart)** (662 lines) — Full name/email/password validation, Google/Facebook/Apple sign-up, `OnboardingData` ingestion into `AppState`, and tappable privacy footer.
- **[lib/screens/forgot_password_screen.dart](lib/screens/forgot_password_screen.dart)** (552 lines) — Email reset link request form (pre-filled from `LoginScreen`) + animated inbox confirmation card with resend and change-email actions.
- **[lib/screens/privacy_notice_screen.dart](lib/screens/privacy_notice_screen.dart)** (199 lines) — Full data-ownership commitment, ML methodology overview, non-clinical decision-support disclaimer, and urgent obstetric warning signs.

### 4.4 Post-Auth Main App Screens (`lib/screens/main/`)
- **[lib/screens/main/main_shell_screen.dart](lib/screens/main/main_shell_screen.dart)** (155 lines) — Adaptive 5-tab bottom navigation bar (`Home`, `Delivery`, `Vitals`, `Care`, `Profile`) backed by an `IndexedStack`.
- **[lib/screens/main/home_screen.dart](lib/screens/main/home_screen.dart)** (895 lines) — Personalized greeting, interactive `Week X of 40` milestone card, live `Delivery Plan Second Opinion` split card (`Update inputs` & `View report`), 2×2 vitals/BMI/kick snapshot grid (with instant `+1` kick button), daily maternal mood check-in, and birth-readiness shortcut.
- **[lib/screens/main/delivery_assessment_screen.dart](lib/screens/main/delivery_assessment_screen.dart)** (959 lines) — Pre-filled maternal baseline (week, age, weight, live BMI) with one-tap `Sync` from latest vitals, parity & prior C-section pill selectors, systolic/diastolic BP & fasting glucose inputs, fetal presentation cards, and clinical risk-factor multi-select.
- **[lib/screens/main/delivery_result_screen.dart](lib/screens/main/delivery_result_screen.dart)** (655 lines) — Dual `Normal Delivery %` vs. `C-Section Fit %` tiles & ratio bar, outlook tier badge, clinical input snapshot chips, ranked protective vs. elevated-attention factor cards, tailored `Questions for your OB-GYN`, and medical notice link.
- **[lib/screens/main/vitals_tracker_screen.dart](lib/screens/main/vitals_tracker_screen.dart)** (1,189 lines) — 3-tab health tracker (`BP & Sugar`, `Weight & BMI`, `Kick Counter`) with bottom-sheet reading loggers, status badges, `Metric`/`Imperial` toggle, weekly weight bar chart, and circular 10-kick ring counter.
- **[lib/screens/main/birth_prep_screen.dart](lib/screens/main/birth_prep_screen.dart)** (773 lines) — Delivery readiness progress bar, categorized checklists (`Birth Plan`, `Hospital Bag`, `Baby Essentials`), custom checklist item bottom sheet, and 4 illustrated third-trimester care guides.
- **[lib/screens/main/profile_screen.dart](lib/screens/main/profile_screen.dart)** (895 lines) — Maternal profile & pregnancy week editor sheet, baseline stats bar, `UnitTogglePill`, live `System`/`Light`/`Dark` appearance selector, onboarding goals customizer, `Privacy & Medical Notice` link, onboarding wizard launcher, and `Log out`.

---

## 5. Verification Summary

- **`lib/theme/app_theme.dart` diff:** `0` changes (exact theme, palette, and colors preserved).
- **`flutter analyze`:** `No issues found!` (exit code `0`).
- **`flutter test`:** `3/3` unit & widget tests passed (exit code `0`) in `test/widget_test.dart`.

---

## 6. Future Production Roadmap

1. **Cloud Auth & Persistent Encrypted Storage** — Connect Firebase/Supabase Auth + OAuth SDKs and persist `AppState` locally with encrypted storage (`flutter_secure_storage` / SQLite).
2. **Trained ML Model Weights Integration** — Replace or calibrate `DeliveryPredictionEngine` coefficients with trained dataset weights (TFLite / ONNX / FastAPI endpoint) validated on clinical obstetric cohorts.
3. **Bangla Localization (`l10n`)** — Add English/Bangla language toggle using `flutter_localizations` and `Gorbho_Bangla_Font.png`.
4. **Release Packaging & Asset Optimization** — Crop/compress the large PNGs in `assets/images/`, bundle `Outfit` and `Inter` `.ttf` fonts offline, add Android release `INTERNET` permission & macOS `network.client` entitlement, and configure custom launcher icons & release signing.
