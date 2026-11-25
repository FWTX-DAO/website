#!/usr/bin/env sh
# Render scripts/one-pager/index.html to public/fort-worth-dao-1-pager.pdf (US Letter).
# Uses Chrome/Chromium headless. Override the browser with CHROME_PATH=/path/to/chrome.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/scripts/one-pager/index.html"
OUT="${1:-$ROOT/public/fort-worth-dao-1-pager.pdf}"

find_chrome() {
  if [ -n "${CHROME_PATH:-}" ]; then echo "$CHROME_PATH"; return; fi
  for c in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser"; do
    [ -x "$c" ] && { echo "$c"; return; }
  done
  for c in google-chrome google-chrome-stable chromium chromium-browser; do
    command -v "$c" >/dev/null 2>&1 && { command -v "$c"; return; }
  done
  # Playwright's cached Chromium, if present
  found="$(find "$HOME/Library/Caches/ms-playwright" "$HOME/.cache/ms-playwright" \
    \( -path '*chrome-mac*/Contents/MacOS/*' -o -path '*chrome-linux*/chrome' \) -type f -perm -u+x 2>/dev/null \
    | grep -v -i -E 'helper|crashpad|headless_shell' | sort -r | head -n 1)"
  [ -n "$found" ] && { echo "$found"; return; }
  echo "No Chrome/Chromium found. Set CHROME_PATH." >&2
  exit 1
}

CHROME="$(find_chrome)"
"$CHROME" --headless --disable-gpu --no-pdf-header-footer --allow-file-access-from-files \
  --virtual-time-budget=10000 --run-all-compositor-stages-before-draw \
  --print-to-pdf="$OUT" "file://$SRC" 2>/dev/null

echo "Wrote $OUT"
