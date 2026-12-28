# Gorbho — Known Issues & Remaining Production Items

> **Last updated:** December 28, 2026  
> **Verification status:** `flutter analyze` → **0 issues found** · `flutter test` → **All 3 test suites passed**  
> **Design constraint honored:** `lib/theme/app_theme.dart` (`AppColors`, `AppPalette`, `AppTheme`) was kept **100% unmodified** so all brand colors and Light/Dark tokens remain exact.

---

## 1. Recently Resolved Issues

The following major issues from the initial repository audit have been **resolved**:

- **Resolved (`KI-001` — Outdated widget test suite):** Rewrote [test/widget_test.dart](test/widget_test.dart) with unit tests for `DeliveryPredictionEngine` and widget tests covering `Splash → Privacy → Goals`, `Login → ForgotPassword`, `Login → 5-Tab MainShellScreen`, and `Home → DeliveryResultScreen`. All tests pass.
- **Resolved (`KI-002` — Dropped `OnboardingData`):** [weight_screen.dart](lib/screens/onboarding/weight_screen.dart#L88-L93) now forwards `widget.data` into `SignupScreen(data: widget.data)` via `push` (fixing Step-4 back navigation), and both `SignupScreen` and `LoginScreen` preserve `OnboardingData` into `AppState.instance.completeAuth(...)`.
- **Resolved (`KI-018` — Analyzer warnings):** Removed unused `google_fonts` import in `splash_screen.dart` and unused static color fields in `privacy_screen.dart`; `flutter analyze` now exits cleanly with `0` issues.
- **Resolved (Missing post-auth & password-reset pages):** Implemented `ForgotPasswordScreen`, `PrivacyNoticeScreen`, `MainShellScreen`, `HomeScreen`, `DeliveryAssessmentScreen`, `DeliveryResultScreen`, `VitalsTrackerScreen`, `BirthPrepScreen`, and `ProfileScreen` (including live `System`/`Light`/`Dark` mode switching and `Metric`/`Imperial` unit syncing).
- **Resolved (Horizontal text overflow under wide fonts / large text scales):** Added `Flexible`/`Expanded`/`Wrap` guards across key horizontal `Row` layouts in `PrivacyScreen`, `LoginScreen`, `SignupScreen`, `ForgotPasswordScreen`, `HomeScreen`, `VitalsTrackerScreen`, `BirthPrepScreen`, and `ProfileScreen`.

---

## 2. Remaining Technical & Platform Issues

### REM-001 · Missing `INTERNET` permission in Android release manifest (High)
- **Location:** [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)
- **Detail:** `android.permission.INTERNET` is currently declared only in `debug/` and `profile/` manifests. Android **release** builds need it for runtime `google_fonts` downloads and future backend/API calls.
- **Fix:** Add `<uses-permission android:name="android.permission.INTERNET"/>` to `main/AndroidManifest.xml` and bundle `Outfit` + `Inter` `.ttf` fonts locally.

### REM-002 · Missing `com.apple.security.network.client` entitlement on macOS (High)
- **Locations:** [macos/Runner/DebugProfile.entitlements](macos/Runner/DebugProfile.entitlements), [macos/Runner/Release.entitlements](macos/Runner/Release.entitlements)
- **Detail:** Sandboxed macOS builds lack outbound client network entitlement, blocking `google_fonts` HTTP fetching and future cloud APIs.
- **Fix:** Add `<key>com.apple.security.network.client</key><true/>` to both `.entitlements` files.

### REM-003 · Height & Weight wheel edge-range clamping & controller lifecycle (Medium)
- **Locations:** [lib/screens/onboarding/height_screen.dart](lib/screens/onboarding/height_screen.dart#L24-L82), [lib/screens/onboarding/weight_screen.dart](lib/screens/onboarding/weight_screen.dart#L25-L79)
- **Detail:**
  - `HeightScreen` allows Imperial selections `3'0"`–`7'11"` while clamping stored `heightCm` to `120–220 cm` (`3'11"`–`7'3"`).
  - `WeightScreen._setFromKg` floors `_whole` before rounding tenths (`60.96 → 60.9`).
  - Both screens dispose and recreate `FixedExtentScrollController` inside `setState` on unit toggle rather than calling `jumpToItem` post-frame.

### REM-004 · Uncompressed & unused high-resolution PNG assets — 15.66 MB (Medium)
- **Locations:** `assets/images/`, [pubspec.yaml](pubspec.yaml#L23-L25)
- **Detail:**
  - `Gorbho.png` (`3.30 MB`) and `Gorbho_Bangla_Font.png` (`3.51 MB`) are currently unused (`6.81 MB`).
  - `Gorbho_Logo2.png` (`5.22 MB`, `2048×2048`) and `Gorbho_English_Font.png` (`3.40 MB`, `2688×1512`) contain ~76–78% transparent margin padding.
- **Fix:** Trim transparent padding, export `@3x` PNGs or SVGs, and exclude unused files until Bangla localization lands.

### REM-005 · Offline font bundling (Medium)
- **Location:** [pubspec.yaml](pubspec.yaml#L13)
- **Detail:** `Outfit` and `Inter` are fetched at runtime by `google_fonts` rather than bundled under `assets/fonts/`.

### REM-006 · Brand purple button contrast note (Design trade-off)
- **Location:** [lib/theme/app_theme.dart](lib/theme/app_theme.dart)
- **Detail:** Per project design rules, the exact brand palette (`#A783D4` light / `#B492DF` dark with white button labels) is preserved untouched. Note that white text on pastel purple measures `3.07:1` (light) and `2.59:1` (dark), below strict WCAG AA `4.5:1` for small text if formal accessibility compliance is later required.

### REM-007 · Onboarding vertical overflow on landscape / very short viewports (Low)
- **Locations:** `privacy_screen.dart`, `birth_year_screen.dart`, `height_screen.dart`, `weight_screen.dart`
- **Detail:** Fixed picker heights (`180–310px`) + non-scrollable columns assume portrait phone orientation (`iOS` `Info.plist` currently allows landscape orientations). Locking orientation to portrait on mobile or adding `LayoutBuilder` scaling is recommended before store release.

### REM-008 · Stock launcher icons, native launch screens & release signing (Release)
- **Locations:** `android/`, `ios/`, `macos/`, `web/`, `windows/`, `linux/`
- **Detail:** Native app icons, native launch screens, `web/manifest.json` (`#0175C2`), lowercase `gorbho` app labels on Android/desktop/web, and Android release keystore signing (`android/app/build.gradle.kts:37`) still use Flutter template defaults.

---

## 3. Remaining Backend, ML Dataset & Localization Scope

1. **Trained ML Model Weights Integration** — `DeliveryPredictionEngine` (`lib/models/delivery_assessment.dart`) currently implements a transparent, deterministic obstetric feature-scoring model so the UI and explainability report work end-to-end offline. Swap or calibrate its weights once the trained C-section dataset model (TFLite / ONNX / REST endpoint) is finalized.
2. **Real Backend Auth & Persistent Storage** — `AppState` (`lib/models/app_state.dart`) currently stores session, profile, vitals logs, and checklist progress in memory for the running session. Connect Firebase/Supabase Auth + encrypted local persistence (`SQLite` / `Hive` / `flutter_secure_storage`) so data survives app restarts.
3. **Bangla Localization (`l10n`)** — Add `flutter_localizations` + English/Bangla `.arb` files and integrate `assets/images/Gorbho_Bangla_Font.png` for Bengali users.
