#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
checkout="${NULL_CHROMIUM_CHECKOUT:-$root/checkout}"
src="$checkout/src"
out=out/NullMac
revision="$(cat "$root/chromium-revision")"
jobs="${NULL_CHROMIUM_JOBS:-}"
ninja_args=()

if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  printf '%s\n' 'This build targets a macOS arm64 host.' >&2
  exit 1
fi
if ! xcodebuild -version; then
  printf '%s\n' 'A complete Xcode installation is required by the Chromium macOS build.' >&2
  exit 1
fi
if ! xcodebuild -checkFirstLaunchStatus || ! xcrun --sdk macosx --show-sdk-version; then
  printf '%s\n' 'Complete Xcode first launch and verify that the macOS SDK is available.' >&2
  exit 1
fi
if [[ "$checkout" != /* || "$checkout" == *' '* ]]; then
  printf '%s\n' 'Set NULL_CHROMIUM_CHECKOUT to an absolute path without spaces.' >&2
  exit 1
fi
if [[ -n "$jobs" ]]; then
  if [[ ! "$jobs" =~ ^[1-9][0-9]*$ ]]; then
    printf '%s\n' 'Set NULL_CHROMIUM_JOBS to a positive integer.' >&2
    exit 1
  fi
  ninja_args=(-j "$jobs")
fi
for command in gclient gn autoninja; do
  if ! command -v "$command" >/dev/null; then
    printf 'Chromium depot_tools is required on PATH (%s missing).\n' "$command" >&2
    exit 1
  fi
done

mkdir -p "$checkout"
cd "$checkout"
if [[ ! -f .gclient ]]; then
  gclient config --name src https://chromium.googlesource.com/chromium/src.git
fi
if [[ ! -f .null-sync-complete || "$(cat .null-sync-complete)" != "$revision" ]]; then
  gclient sync --no-history --revision "src@$revision"
  printf '%s\n' "$revision" > .null-sync-complete
fi
if [[ "$(git -C "$src" rev-parse HEAD)" != "$revision" ]]; then
  printf 'This checkout must use Chromium revision %s.\n' "$revision" >&2
  exit 1
fi

"$root/scripts/prepare-source.sh" "$src"
cd "$src"
if [[ -f "$out/args.gn" ]] && ! cmp -s "$root/args-mac-arm64.gn" "$out/args.gn"; then
  printf 'Build options differ in %s. Use a fresh output directory or review args.gn.\n' "$out" >&2
  exit 1
fi
mkdir -p "$out"
cp "$root/args-mac-arm64.gn" "$out/args.gn"
gn gen "$out"
autoninja -C "$out" ${ninja_args[@]+"${ninja_args[@]}"} chrome
test -x "$out/Swash.app/Contents/MacOS/Swash"
printf 'Built %s/%s/Swash.app\n' "$src" "$out"
