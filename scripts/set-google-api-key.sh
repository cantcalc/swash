#!/usr/bin/env bash
# Put your own Google API key into a built Swash.app (turns on Safe Browsing).
# The key is read from a file outside the repository and is never printed.
# Run again after each rebuild. release-mac.sh removes the key from releases.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
keyfile="${SWASH_API_KEY_FILE:-$HOME/.config/swash/google-api-key}"
checkout="${NULL_CHROMIUM_CHECKOUT:-$(cat "$root/.qa/active-checkout.txt" 2>/dev/null || echo "$root/checkout")}"
app="${1:-$checkout/src/out/NullMac/Swash.app}"
plist="$app/Contents/Frameworks/Swash Framework.framework/Resources/Info.plist"

[[ -f "$plist" ]] || { printf 'Swash.app not found: %s\n' "$app" >&2; exit 1; }
[[ -s "$keyfile" ]] || { printf 'Put your API key in %s first.\n' "$keyfile" >&2; exit 1; }
key="$(tr -d '[:space:]' < "$keyfile")"
plutil -replace GOOGLE_API_KEY -string "$key" "$plist"
printf 'API key added to %s\nQuit and reopen Swash.\n' "$app"
