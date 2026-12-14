#!/usr/bin/env bash
# Compare the Chromium version Swash is built from with current Chrome stable for macOS arm64.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
checkout="${NULL_CHROMIUM_CHECKOUT:-$(cat "$root/.qa/active-checkout.txt" 2>/dev/null || echo "$root/checkout")}"
current="$(awk -F= '{printf "%s%s", s, $2; s="."}' "$checkout/src/chrome/VERSION")"
url='https://versionhistory.googleapis.com/v1/chrome/platforms/mac_arm64/channels/stable/versions/all/releases?filter=endtime=none'

curl -fsS "$url" | CURRENT="$current" python3 -c '
import json, os, sys
key = lambda v: [int(x) for x in v.split(".")]
releases = json.load(sys.stdin)["releases"]
current = os.environ["CURRENT"]
wide = max((r["version"] for r in releases if r.get("fraction", 0) >= 0.5), key=key)
newest = max((r["version"] for r in releases), key=key)
print(f"Swash base:        {current}")
print(f"Chrome stable:     {wide}")
if newest != wide:
    print(f"Rolling out:       {newest}")
print("UPDATE NEEDED" if key(wide) > key(current) else "Up to date")
'
