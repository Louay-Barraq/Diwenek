#!/usr/bin/env bash
# Builds the personal test APK ("ديوانك Dev", com.louaybarraq.diwenek.dev).
# Every Pro feature is unlocked and it installs next to the Play Store app.
# Usage: ./build_dev.sh            build the APK
#        ./build_dev.sh --install  build and install on the connected phone (adb)
set -euo pipefail
cd "$(dirname "$0")"
INSTALL=false
ARGS=()
for a in "$@"; do
  if [[ $a == --install ]]; then INSTALL=true; else ARGS+=("$a"); fi
done
DEFINES=()
[[ -f config/env.json ]] && DEFINES=(--dart-define-from-file=config/env.json)
flutter build apk --release --flavor dev ${DEFINES[@]+"${DEFINES[@]}"} ${ARGS[@]+"${ARGS[@]}"}
APK=build/app/outputs/flutter-apk/app-dev-release.apk
echo "APK: $APK"
if $INSTALL; then adb install -r "$APK"; fi
