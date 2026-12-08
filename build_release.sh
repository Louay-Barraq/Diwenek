#!/usr/bin/env bash
# Builds the signed Play Store bundle.
# Needs android/key.properties (upload key) and config/env.json (RevenueCat keys).
set -euo pipefail
cd "$(dirname "$0")"
DEFINES=()
if [[ -f config/env.json ]]; then
  DEFINES=(--dart-define-from-file=config/env.json)
else
  echo "warning: config/env.json missing, building without RevenueCat keys (paywall disabled)" >&2
fi
flutter build appbundle --release --flavor prod ${DEFINES[@]+"${DEFINES[@]}"} "$@"
echo "AAB: build/app/outputs/bundle/prodRelease/app-prod-release.aab"
