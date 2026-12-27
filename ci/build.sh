#!/usr/bin/env bash
set -euo pipefail
echo "ANDROID_HOME=${ANDROID_HOME:-} ANDROID_SDK_ROOT=${ANDROID_SDK_ROOT:-}"
SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/Android/Sdk}}"
SDKMANAGER="$SDK/cmdline-tools/latest/bin/sdkmanager"
[ -x "$SDKMANAGER" ] || SDKMANAGER="$(command -v sdkmanager)"
echo "sdkmanager: $SDKMANAGER"
yes | "$SDKMANAGER" --licenses >/dev/null || true
"$SDKMANAGER" "platforms;android-37" "build-tools;37.0.0" "ndk;30.0.16248370" "cmake;3.22.1" || \
"$SDKMANAGER" "platforms;android-37.0" "build-tools;37.0.0" "ndk;30.0.16248370" "cmake;3.22.1"
if ! command -v gradle >/dev/null; then
  curl -fsSL -o /tmp/gradle.zip https://services.gradle.org/distributions/gradle-9.8.0-bin.zip
  unzip -q /tmp/gradle.zip -d /tmp
  export PATH="/tmp/gradle-9.8.0/bin:$PATH"
fi
gradle --version
gradle :app:assembleDebug --console=plain
ls -lh app/build/outputs/apk/debug/
