#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

"$ROOT_DIR/ios/Scripts/generate-project.sh"

xcodebuild \
  -workspace "$ROOT_DIR/ios/PokeLenny.xcworkspace" \
  -scheme PokeLennyMobile \
  -destination "platform=iOS Simulator,name=iPhone 17" \
  build
