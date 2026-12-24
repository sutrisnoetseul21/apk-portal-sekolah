#!/usr/bin/env bash
set -e

FLUTTER_BIN="/home/sutris-remote/development/flutter/bin/flutter"
DART_BIN="/home/sutris-remote/development/flutter/bin/cache/dart-sdk/bin/dart"
DIST_DIR="dist"

mkdir -p "$DIST_DIR"

SCHOOL_KEY="$1"
BUILD_MODE="${2:-apk}" # apk | --aab | aab

if [ -z "$SCHOOL_KEY" ]; then
  echo "Usage: ./build_single_school.sh <school_key> [--aab]"
  exit 1
fi

case "$SCHOOL_KEY" in
  "smpn1majenang")
    APP_NAME="PORTAL SMPN1 Majenang"
    APP_ID="id.haflaitsolution.portal_smpn1_majenang"
    BASE_URL="https://smpn1majenang.sch.id/api/v1"
    SCHOOL_CODE="20528991"
    ;;
  "smpn3kedungreja")
    APP_NAME="Portal SMPN3 Kedungreja"
    APP_ID="id.haflaitsolution.portal_smpn3_kedungreja"
    BASE_URL="https://smpn3kedungreja.sch.id/api/v1"
    SCHOOL_CODE="20331747"
    ;;
  "smpn1sampang")
    APP_NAME="PORTAL SMPN1 Sampang"
    APP_ID="id.haflaitsolution.portal_smpn1_sampang"
    BASE_URL="https://smp1sampang.sch.id/api/v1"
    SCHOOL_CODE="20528992"
    ;;
  *)
    echo "Unknown school: $SCHOOL_KEY"
    exit 1
    ;;
esac

LOGO_PATH="assets/schools/$SCHOOL_KEY/logo.png"
SCHOOL_GOOGLE_SERVICES="assets/schools/$SCHOOL_KEY/google-services.json"
SYMBOLS_DIR="$DIST_DIR/symbols/$SCHOOL_KEY"
CLEAN_NAME=$(echo "$APP_NAME" | tr ' ' '-')

mkdir -p "$SYMBOLS_DIR"

echo "----------------------------------------------------------------------"
echo "📦 Building for     : $APP_NAME"
echo "🆔 Application ID   : $APP_ID"
echo "🌐 Base URL         : $BASE_URL"
echo "🎨 Logo Source      : $LOGO_PATH"
echo "🛠  Build Mode       : $BUILD_MODE"
echo "----------------------------------------------------------------------"

if [ -f "$LOGO_PATH" ]; then
  echo ">> Updating assets/images/logo_sekolah.png..."
  cp "$LOGO_PATH" "assets/images/logo_sekolah.png"

  echo ">> Generating launcher icons..."
  cat <<EOF > flutter_launcher_icons.yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "$LOGO_PATH"
  min_sdk_android: 24
EOF
  $DART_BIN run flutter_launcher_icons -f flutter_launcher_icons.yaml
fi

if [ -f "$SCHOOL_GOOGLE_SERVICES" ]; then
  echo ">> Applying school-specific google-services.json..."
  cp "$SCHOOL_GOOGLE_SERVICES" "android/app/google-services.json"
else
  if ! grep -q "\"package_name\": \"$APP_ID\"" "android/app/google-services.json" 2>/dev/null; then
    echo "⚠️  WARNING: android/app/google-services.json belum memiliki package_name '$APP_ID'."
    echo "   Letakkan konfigurasi Firebase produksi di $SCHOOL_GOOGLE_SERVICES sebelum build Play Store."
    exit 1
  fi
fi

EXTRA_DEFINES=()
if [ -n "$PRIVACY_POLICY_URL" ]; then
  EXTRA_DEFINES+=(--dart-define=PRIVACY_POLICY_URL="$PRIVACY_POLICY_URL")
fi

EXTRA_GRADLE_PROPS=()
if [ -n "$KEY_PROPERTIES" ]; then
  EXTRA_GRADLE_PROPS+=("-PKEY_PROPERTIES=$KEY_PROPERTIES")
fi

if [ "$BUILD_MODE" = "--aab" ] || [ "$BUILD_MODE" = "aab" ]; then
  echo ">> Compiling Play Store App Bundle (.aab) with obfuscation..."
  $FLUTTER_BIN build appbundle --release \
    --obfuscate --split-debug-info="$SYMBOLS_DIR" \
    -PAPP_NAME="$APP_NAME" \
    -PAPP_ID="$APP_ID" \
    "${EXTRA_GRADLE_PROPS[@]}" \
    --dart-define=BASE_URL="$BASE_URL" \
    --dart-define=APP_NAME="$APP_NAME" \
    --dart-define=SCHOOL_CODE="$SCHOOL_CODE" \
    "${EXTRA_DEFINES[@]}"

  cp build/app/outputs/bundle/release/app-release.aab "$DIST_DIR/${CLEAN_NAME}.aab"
  echo "✅ Play Store AAB built: $DIST_DIR/${CLEAN_NAME}.aab"
  echo "🔐 Debug symbols saved : $SYMBOLS_DIR"
  exit 0
fi

echo ">> Compiling Split APKs with obfuscation..."
$FLUTTER_BIN build apk --release --split-per-abi \
  --obfuscate --split-debug-info="$SYMBOLS_DIR" \
  -PAPP_NAME="$APP_NAME" \
  -PAPP_ID="$APP_ID" \
  "${EXTRA_GRADLE_PROPS[@]}" \
  --dart-define=BASE_URL="$BASE_URL" \
  --dart-define=APP_NAME="$APP_NAME" \
  --dart-define=SCHOOL_CODE="$SCHOOL_CODE" \
  "${EXTRA_DEFINES[@]}"

cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$DIST_DIR/${CLEAN_NAME}-arm64-v8a.apk"
cp build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk "$DIST_DIR/${CLEAN_NAME}-armeabi-v7a.apk"
cp build/app/outputs/flutter-apk/app-x86_64-release.apk "$DIST_DIR/${CLEAN_NAME}-x86_64.apk"

echo ">> Compiling Universal APK with obfuscation..."
$FLUTTER_BIN build apk --release \
  --obfuscate --split-debug-info="$SYMBOLS_DIR" \
  -PAPP_NAME="$APP_NAME" \
  -PAPP_ID="$APP_ID" \
  "${EXTRA_GRADLE_PROPS[@]}" \
  --dart-define=BASE_URL="$BASE_URL" \
  --dart-define=APP_NAME="$APP_NAME" \
  --dart-define=SCHOOL_CODE="$SCHOOL_CODE" \
  "${EXTRA_DEFINES[@]}"

cp build/app/outputs/flutter-apk/app-release.apk "$DIST_DIR/${CLEAN_NAME}-universal.apk"

echo "✅ All APKs built successfully for $APP_NAME!"
echo "🔐 Debug symbols saved: $SYMBOLS_DIR"
