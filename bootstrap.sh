#!/usr/bin/env bash
set -euo pipefail
: "${PREFIX:?Termux PREFIX required}"
repo=${1:-}
[[ $repo =~ ^[A-Za-z0-9_-]+/[A-Za-z0-9_.-]+$ ]] || { echo 'Usage: bash bootstrap.sh OWNER/REPO'; exit 2; }
for c in node curl unzip sha256sum bash; do command -v "$c" >/dev/null || { echo "Missing $c"; exit 1; }; done
base=$(cd "$(dirname "$0")" && pwd)
root="$PREFIX/lib/blure-distribution"
mkdir -p "$root" "$PREFIX/bin"
launcher="$PREFIX/bin/blure"
if [[ -e $launcher ]]; then
 if ! grep -Fq 'blure-distribution/manager.sh' "$launcher"; then
  grep -Eq 'blure-cli-0\.[123]\.[01]/cli\.js' "$launcher" || { echo 'Unknown launcher; refusing overwrite'; exit 1; }
  cp "$launcher" "$root/legacy-launcher"
 fi
fi
cp "$base/manager.sh" "$root/manager.sh"
printf '%s\n' "$repo" > "$root/repo"
tmp=$(mktemp "$PREFIX/bin/.blure.XXXXXX")
printf '#!%s\nexec bash "%s/manager.sh" "$@"\n' "$(command -v bash)" "$root" > "$tmp"
chmod 755 "$tmp"; mv "$tmp" "$launcher"
echo 'Bootstrap installed. Run blure install.'
