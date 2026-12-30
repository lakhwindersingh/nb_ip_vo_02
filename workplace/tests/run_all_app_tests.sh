#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

APPS=(
  "boardless_p2p_tabletop_platform"
  "crossword_and_word_hunt_platform"
  "indian_card_games_platform"
  "indian_games_platform"
  "ios_puzzle_platform"
  "progressive_maze_games_platform"
  "tactile_puzzle_platform"
)

echo "🧪 Running Swift test suites across all ${#APPS[@]} app modules..."

SWIFT_CMD=(swift test)
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = "1" ]; then
  SWIFT_CMD=(arch -arm64 swift test)
fi

FAILED=0
for mod in "${APPS[@]}"; do
  MOD_PATH="${ROOT_DIR}/workplace/modules/${mod}"
  echo "▶ Testing ${mod}..."
  if ! (cd "${MOD_PATH}" && "${SWIFT_CMD[@]}"); then
    echo "❌ ${mod} failed!"
    FAILED=1
  else
    echo "✅ ${mod} passed."
  fi
done

if [ "${FAILED}" -ne 0 ]; then
  echo "❌ One or more app test suites failed."
  exit 1
fi

echo "📦 Checking .xcodeproj bundle ID uniqueness across all apps..."
python3 "${ROOT_DIR}/workplace/tests/check_xcodeproj_bundles.py"

if command -v swiftlint >/dev/null 2>&1 && [ -f "${ROOT_DIR}/.swiftlint.yml" ]; then
  echo "🧹 Running SwiftLint auto-fix & strict lint across all ${#APPS[@]} app modules..."
  swiftlint --fix --quiet --config "${ROOT_DIR}/.swiftlint.yml" "${ROOT_DIR}/workplace/modules"
  swiftlint lint --strict --quiet --config "${ROOT_DIR}/.swiftlint.yml" "${ROOT_DIR}/workplace/modules"
  echo "✅ SwiftLint passed (0 violations)."
fi

echo "🎉 All ${#APPS[@]} app test suites passed!"
