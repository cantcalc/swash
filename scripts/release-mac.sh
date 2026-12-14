#!/usr/bin/env bash
# Packages the built Swash.app for a GitHub release.
#
#   ./scripts/release-mac.sh            # make dist/Swash-<VERSION>-mac-arm64.zip and .sig
#   ./scripts/release-mac.sh --publish  # also create the GitHub release v<VERSION>
#
# Build first with ./scripts/build-mac.sh. Signing the archive needs the update
# key (see scripts/update-key.swift); installed copies of Swash only accept
# archives signed with it.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
checkout="${NULL_CHROMIUM_CHECKOUT:-$root/checkout}"
src="$checkout/src"
app="$src/out/NullMac/Swash.app"
repo="${SWASH_REPO:-cantcalc/swash}"
version="$(tr -d '[:space:]' < "$root/VERSION")"
name="Swash-$version-mac-arm64.zip"
dist="$root/dist"

if [[ ! -x "$app/Contents/MacOS/Swash" ]]; then
  printf 'Build Swash first: %s is missing.\n' "$app" >&2
  exit 1
fi
if ! grep -q "\"$version\"" "$src/chrome/browser/ui/webui/help/swash_version.h"; then
  printf 'The build is not version %s. Run ./scripts/build-mac.sh again.\n' "$version" >&2
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
ditto "$app" "$work/Swash.app"
# Give the whole bundle a consistent ad-hoc signature, so macOS offers
# "Open Anyway" instead of calling the download damaged.
# A local Google API key (set-google-api-key.sh) must not ship in releases.
plutil -remove GOOGLE_API_KEY "$work/Swash.app/Contents/Frameworks/Swash Framework.framework/Resources/Info.plist" 2>/dev/null || true
codesign --force --deep --sign - "$work/Swash.app"
codesign --verify --deep --strict "$work/Swash.app"

mkdir -p "$dist"
rm -f "$dist/$name" "$dist/$name.sig"
ditto -c -k --sequesterRsrc --keepParent "$work/Swash.app" "$dist/$name"
swift "$root/scripts/update-key.swift" sign "$dist/$name" > "$dist/$name.sig"
printf 'Packaged %s\n' "$dist/$name"

if [[ "${1:-}" == --publish ]]; then
  notes="$root/docs/release-notes/$version.md"
  if [[ ! -f "$notes" ]]; then
    printf 'Write the release notes first: %s\n' "$notes" >&2
    exit 1
  fi
  gh release create "v$version" "$dist/$name" "$dist/$name.sig" \
    --repo "$repo" --title "Swash $version" --notes-file "$notes"
fi
