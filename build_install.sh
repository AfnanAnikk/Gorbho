#!/usr/bin/env bash
set -euo pipefail

# Build and install Gorbho onto RMX3363 (fast incremental build by default).
# Usage:
#   ./build_install.sh           # Fast incremental release build (arm64) + install
#   ./build_install.sh --clean   # Run flutter clean first (slower, full rebuild)
#   ./build_install.sh --debug   # Build debug APK (fastest for quick UI checks)
#   ./build_install.sh --launch  # Launch Gorbho on RMX3363 after install

PROJECT_DIR="/c/Users/MD. SHAFIUL BARI/Desktop/ML APP/Gorbho"
DEVICE_MODEL="RMX3363"
APP_ID="com.gorbho.gorbho"

DO_CLEAN=false
BUILD_MODE="release"
DO_LAUNCH=false

for arg in "$@"; do
  case "$arg" in
    --clean)  DO_CLEAN=true ;;
    --debug)  BUILD_MODE="debug" ;;
    --launch) DO_LAUNCH=true ;;
    -h|--help)
      sed -n '4,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Use --help to see available options." >&2
      exit 1
      ;;
  esac
done

# Locate project directory: script folder first, then fallback path.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/pubspec.yaml" ]; then
  cd "$SCRIPT_DIR"
elif [ -d "$PROJECT_DIR" ] && [ -f "$PROJECT_DIR/pubspec.yaml" ]; then
  cd "$PROJECT_DIR"
else
  echo "Error: Could not find pubspec.yaml in $SCRIPT_DIR or $PROJECT_DIR" >&2
  exit 1
fi

# Locate flutter (supports Git Bash calling flutter or flutter.bat)
FLUTTER=""
if command -v flutter >/dev/null 2>&1; then
  FLUTTER="flutter"
elif command -v flutter.bat >/dev/null 2>&1; then
  FLUTTER="flutter.bat"
else
  echo "Error: flutter is not in PATH." >&2
  exit 1
fi

# Locate adb reliably across PATH, env vars, and common Windows paths
find_adb() {
  local candidate=""
  for cmd in adb adb.exe; do
    if command -v "$cmd" >/dev/null 2>&1; then
      command -v "$cmd"
      return 0
    fi
  done

  for env_sdk in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}"; do
    if [ -n "$env_sdk" ]; then
      candidate="$env_sdk/platform-tools/adb.exe"
      if command -v cygpath >/dev/null 2>&1; then
        candidate="$(cygpath -u "$candidate")"
      fi
      if [ -f "$candidate" ]; then
        echo "$candidate"
        return 0
      fi
      candidate="${candidate%.exe}"
      if [ -f "$candidate" ]; then
        echo "$candidate"
        return 0
      fi
    fi
  done

  if [ -n "${LOCALAPPDATA:-}" ]; then
    candidate="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe"
    if command -v cygpath >/dev/null 2>&1; then
      candidate="$(cygpath -u "$candidate")"
    fi
    if [ -f "$candidate" ]; then
      echo "$candidate"
      return 0
    fi
  fi

  if [ -f "/c/Program Files/platform-tools/adb.exe" ]; then
    echo "/c/Program Files/platform-tools/adb.exe"
    return 0
  fi

  return 1
}

START_TIME=$(date +%s)

# [1/4] Clean only when explicitly requested (skipping keeps Gradle cache warm!)
if [ "$DO_CLEAN" = true ]; then
  echo "[1/4] Cleaning project..."
  "$FLUTTER" clean
else
  echo "[1/4] Skipping clean (cache kept for faster build; pass --clean to force)."
fi

# [2/4] Fetch dependencies only when missing or pubspec changed
if [ "$DO_CLEAN" = true ] \
  || [ ! -f ".dart_tool/package_config.json" ] \
  || [ "pubspec.yaml" -nt ".dart_tool/package_config.json" ] \
  || { [ -f "pubspec.lock" ] && [ "pubspec.lock" -nt ".dart_tool/package_config.json" ]; }; then
  echo "[2/4] Fetching dependencies..."
  "$FLUTTER" pub get
else
  echo "[2/4] Dependencies up to date (skipping pub get)."
fi

# [3/4] Build arm64 APK (release by default; debug with --debug)
APK_PATH="build/app/outputs/flutter-apk/app-${BUILD_MODE}.apk"
echo "[3/4] Building ${BUILD_MODE} APK (arm64)..."
"$FLUTTER" build apk "--${BUILD_MODE}" --target-platform android-arm64 --no-pub

if [ ! -f "$APK_PATH" ]; then
  echo "Error: Expected APK not found at $APK_PATH" >&2
  exit 1
fi

# [4/4] Install onto RMX3363 if connected and authorized
ADB="$(find_adb || true)"
if [ -z "$ADB" ]; then
  echo "[4/4] adb not found. Skipping install."
  echo "APK ready at: $APK_PATH"
  exit 0
fi

DEVICE_LINE="$("$ADB" devices -l 2>/dev/null | tr -d '\r' | awk -v m="$DEVICE_MODEL" 'NR > 1 && $0 ~ ("model:" m "([[:space:]]|$)") {print; exit}' || true)"

if [ -n "$DEVICE_LINE" ]; then
  DEVICE_ID="$(echo "$DEVICE_LINE" | awk '{print $1}')"
  DEVICE_STATE="$(echo "$DEVICE_LINE" | awk '{print $2}')"

  if [ "$DEVICE_STATE" = "device" ]; then
    echo "[4/4] $DEVICE_MODEL detected ($DEVICE_ID). Installing..."
    "$ADB" -s "$DEVICE_ID" install -r "$APK_PATH"

    if [ "$DO_LAUNCH" = true ]; then
      echo "Launching $APP_ID..."
      "$ADB" -s "$DEVICE_ID" shell am start -n "${APP_ID}/.MainActivity" >/dev/null
    fi

    ELAPSED=$(( $(date +%s) - START_TIME ))
    echo "Done in ${ELAPSED}s! Installed on $DEVICE_MODEL."
  else
    echo "[4/4] $DEVICE_MODEL detected ($DEVICE_ID), but state is '$DEVICE_STATE'."
    echo "Check USB debugging prompt/cable on the phone."
    echo "APK ready at: $APK_PATH"
  fi
else
  echo "[4/4] $DEVICE_MODEL not connected. Skipping install."
  echo "APK ready at: $APK_PATH"
fi
