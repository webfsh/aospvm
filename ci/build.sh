#!/usr/bin/env bash
# PixelVM CI build — audited 2026-12-27 evening.
# Fix vs previous ci/build.sh: platforms;android-37 does not exist in the
# SDK repository (API 37 packages carry a minor version: android-37.0).
# The old script's first sdkmanager call therefore failed as a whole batch
# and only the fallback call could succeed. Install the real names directly.
set -euo pipefail

echo "[1/4] SDK location"
echo "ANDROID_HOME=${ANDROID_HOME:-} ANDROID_SDK_ROOT=${ANDROID_SDK_ROOT:-}"
SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/Android/Sdk}}"
SDKMANAGER="$SDK/cmdline-tools/latest/bin/sdkmanager"
[ -x "$SDKMANAGER" ] || SDKMANAGER="$(command -v sdkmanager)"
echo "sdkmanager: $SDKMANAGER"

echo "[2/4] Install SDK packages (already-present ones are skipped by sdkmanager)"
# compileSdk/targetSdk = 37 -> platforms;android-37.0, build-tools 37.0.0.
# NDK r30 (30.0.16248370) is the current LTS; app/build.gradle.kts does not
# pin ndkVersion, so AGP uses the highest NDK in the SDK — install r30
# explicitly so the choice does not depend on the runner image.
# CMake 3.22.1 is pinned in app/build.gradle.kts externalNativeBuild and
# is NOT preinstalled on the GitHub ubuntu image (3.31.5 / 4.1.2 are),
# so it must be installed here.
yes | "$SDKMANAGER" --licenses >/dev/null || true
"$SDKMANAGER" \
  "platforms;android-37.0" \
  "build-tools;37.0.0" \
  "ndk;30.0.16248370" \
  "cmake;3.22.1"

echo "[3/4] Gradle 9.8.0 (wrapper jar is not committed, so fetch the dist)"
if ! command -v gradle >/dev/null; then
  curl -fsSL -o /tmp/gradle.zip https://services.gradle.org/distributions/gradle-9.8.0-bin.zip
  unzip -q /tmp/gradle.zip -d /tmp
  export PATH="/tmp/gradle-9.8.0/bin:$PATH"
fi
gradle --version

echo "[4/4] Assemble debug APK (arm64-v8a only per abiFilters)"
gradle :app:assembleDebug --console=plain --no-daemon
ls -lh app/build/outputs/apk/debug/
