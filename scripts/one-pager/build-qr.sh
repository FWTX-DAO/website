#!/usr/bin/env sh
# Regenerate the QR codes embedded in the one-pager (scripts/one-pager/qr/*.svg).
# Run only when a destination URL changes, then run: pnpm build:one-pager
# Printed QR codes cannot be updated after distribution, so keep these URLs stable.
# Requires macOS (uses CoreImage through scripts/one-pager/qr.js).
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HERE/qr"

# name|url
CODES="
donate|https://buy.stripe.com/9B66oHfy50e1b7C7buak000
sponsor|https://fwtx.city/donate#sponsorship
"

echo "$CODES" | while IFS='|' read -r name url; do
  [ -n "$name" ] || continue
  osascript -l JavaScript "$HERE/qr.js" "$url" "$HERE/qr/$name.svg" >/dev/null
  echo "Wrote scripts/one-pager/qr/$name.svg -> $url"
done
