#!/bin/zsh
# Render PlayMoment App Store posters (8 languages, 6 posters per platform).
# Sources live in ../src; outputs are written next to this script.
#   ios-<lang>/  1320 × 2868  (iPhone 6.9", rendered at 3× from a 440 × 956 canvas)
#   mac-<lang>/  2880 × 1800  (Mac 16:10, rendered at 2× from a 1440 × 900 canvas)
# <lang> is one of en hans hant ja ko es fr de.
set -euo pipefail

cd "$(dirname "$0")"

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
# Isolated profile so renders don't collide with a running Chrome instance.
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT

render_ios() {
  local name="$1" lang="$2"
  mkdir -p "ios-$lang"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --user-data-dir="$PROFILE" --no-first-run --no-default-browser-check \
    --force-device-scale-factor=3 --window-size=440,956 \
    --virtual-time-budget=4000 \
    --screenshot="ios-$lang/${name}.png" \
    "file://$PWD/../src/$lang/ios/${name}.html" 2>/dev/null
}

render_mac() {
  local name="$1" lang="$2"
  mkdir -p "mac-$lang"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --user-data-dir="$PROFILE" --no-first-run --no-default-browser-check \
    --force-device-scale-factor=2 --window-size=1440,900 \
    --virtual-time-budget=4000 \
    --screenshot="mac-$lang/${name}.png" \
    "file://$PWD/../src/$lang/mac/${name}.html" 2>/dev/null
}

ios_posters=(01-library 02-xiangqi 03-snake 04-hanzi 05-sudoku 06-settings)
mac_posters=(01-gomoku 02-xiangqi 03-sudoku 04-hanzi 05-snake 06-settings)
langs=(en hans hant ja ko es fr de)

for lang in $langs; do
  for name in $ios_posters; do
    render_ios "$name" "$lang"
    echo "rendered ios-$lang/${name}.png"
  done
  for name in $mac_posters; do
    render_mac "$name" "$lang"
    echo "rendered mac-$lang/${name}.png"
  done
done
