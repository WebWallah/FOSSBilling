#!/usr/bin/env bash
# Builds the HostXify themes for FOSSBilling 0.8.9 and writes dist/hostxify-theme-0.8.9.zip
# Usage: ./build.sh [path-to-existing-0.8.9-checkout]
#   Without an argument the upstream 0.8.9 tag is cloned into a temp dir.
# Needs: git, node >= 22, npm, zip
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$HERE/dist"
CLEANUP=0

if [ "${1:-}" != "" ]; then
  UP="$(cd "$1" && pwd)"
else
  UP="$(mktemp -d)/fossbilling"
  git clone --quiet --depth 1 --branch 0.8.9 https://github.com/FOSSBilling/FOSSBilling.git "$UP"
  CLEANUP=1
fi

[ -f "$UP/src/themes/huraga/esbuild.mts" ] || { echo "Not a FOSSBilling 0.8.9 checkout: $UP" >&2; exit 1; }

if [ ! -d "$UP/node_modules" ]; then
  (cd "$UP" && npm ci --ignore-scripts --no-audit --no-fund --silent)
fi

for t in hostxify admin_hostxify; do
  rm -rf "$UP/src/themes/$t"
  cp -r "$HERE/themes/$t" "$UP/src/themes/$t"
  (cd "$UP/src/themes/$t" && NODE_ENV=production node esbuild.mts)
done

STAGE="$(mktemp -d)"
cp "$HERE/INSTALL.txt" "$STAGE/"
cp -r "$UP/src/themes/hostxify" "$UP/src/themes/admin_hostxify" "$STAGE/"
find "$STAGE" -name '*.map' -delete

mkdir -p "$OUT"
rm -f "$OUT/hostxify-theme-0.8.9.zip"
(cd "$STAGE" && zip -qr "$OUT/hostxify-theme-0.8.9.zip" .)
rm -rf "$STAGE"
[ "$CLEANUP" = 1 ] && rm -rf "$(dirname "$UP")"

echo "Built $OUT/hostxify-theme-0.8.9.zip"
sha256sum "$OUT/hostxify-theme-0.8.9.zip" 2>/dev/null || shasum -a 256 "$OUT/hostxify-theme-0.8.9.zip"
