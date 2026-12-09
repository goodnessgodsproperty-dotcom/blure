#!/usr/bin/env bash
set -euo pipefail
repo=${1:?Usage: bash install.sh OWNER/REPO}
[[ $repo =~ ^[A-Za-z0-9_-]+/[A-Za-z0-9_.-]+$ ]] || exit 2
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
for f in bootstrap.sh manager.sh; do curl -fsSL "https://raw.githubusercontent.com/$repo/main/$f" -o "$tmp/$f"; done
bash "$tmp/bootstrap.sh" "$repo"
blure install
