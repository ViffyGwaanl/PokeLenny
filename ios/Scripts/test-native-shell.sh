#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

echo "[apple-shell] generating Xcode project"
"$ROOT_DIR/ios/Scripts/generate-project.sh"

# Keep this list aligned with packages that currently declare test targets.
for package in PokeLennyDomain PokeLennyContent PokeLennyPersistence PokeLennyAI PokeLennyGameKit PokeLennyUI; do
  echo "[apple-shell] testing package: $package"
  (cd "$ROOT_DIR/ios/Packages/$package" && swift test)
done

echo "[apple-shell] building iOS target"
xcodebuild \
  -workspace "$ROOT_DIR/ios/PokeLenny.xcworkspace" \
  -scheme PokeLennyMobile \
  -destination "platform=iOS Simulator,name=iPhone 17" \
  build

echo "[apple-shell] building macOS target"
xcodebuild \
  -workspace "$ROOT_DIR/ios/PokeLenny.xcworkspace" \
  -scheme PokeLennyMac \
  -destination "platform=macOS" \
  build
