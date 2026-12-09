#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
repo=$(cat "$root/repo")
base="https://raw.githubusercontent.com/$repo/main"
cmd=${1:-}
case "$cmd" in install|update|repair|versions|rollback|uninstall) ;; *)
 if [[ -f $root/current ]]; then v=$(cat "$root/current"); exec node "$root/versions/$v/cli.js" "$@"; fi
 if [[ -f $root/legacy-launcher && ! -f $root/disabled ]]; then exec bash "$root/legacy-launcher" "$@"; fi
 echo 'Blure bootstrap: blure install | update | versions | rollback | uninstall'; exit 0;; esac
mkdir -p "$root/versions"
mkdir "$root/lock" || { echo 'Another operation is active (or stale lock)'; exit 1; }
tmp=$(mktemp -d "$root/work.XXXXXX")
trap 'rm -rf "$tmp"; rmdir "$root/lock"' EXIT
atomic(){ printf '%s\n' "$2" > "$tmp/pointer"; mv "$tmp/pointer" "$root/$1"; }
case "$cmd" in
 uninstall) rm -f "$root/current" "$root/previous"; touch "$root/disabled"; echo 'Runtime deactivated; cached versions and user data retained'; exit;;
 rollback) [[ -f $root/previous ]] || { echo 'No managed previous version'; exit 1; }; v=$(cat "$root/previous"); [[ -f $root/versions/$v/cli.js ]]; old=$(cat "$root/current"); atomic current "$v"; atomic previous "$old"; exit;;
esac
curl -fsSL --retry 2 --max-time 60 "$base/releases.json" -o "$tmp/manifest"
if [[ $cmd == versions ]]; then node -e 'console.log(Object.keys(JSON.parse(require("fs").readFileSync(process.argv[1])).versions).join("\n"))' "$tmp/manifest"; exit; fi
arg=${2:-stable}; [[ $# -le 2 ]] || exit 2
read -r v hash < <(node -e 'const m=JSON.parse(require("fs").readFileSync(process.argv[1])), a=process.argv[2],v=a==="--preview"?m.preview:a==="stable"||a==="--check"?m.stable:a,h=m.versions[v]?.sha256;if(!/^\d+\.\d+\.\d+$/.test(v)||! /^[a-f0-9]{64}$/.test(h))process.exit(2);console.log(v,h)' "$tmp/manifest" "$arg")
old=$(cat "$root/current" 2>/dev/null || true)
echo "Installed: ${old:-unmanaged}; available: $v"
[[ $arg != --check ]] || exit 0
if [[ $old == "$v"-* && $cmd == update ]]; then echo 'Already current'; exit; fi
curl -fsSL --retry 2 --max-time 120 "https://github.com/$repo/releases/download/v$v/blure-$v.zip" -o "$tmp/package.zip"
printf '%s  %s\n' "$hash" "$tmp/package.zip" | sha256sum -c -
# Only trusted publisher archives; reject traversal and symlinks before extraction.
unzip -Z1 "$tmp/package.zip" | node -e 'const s=require("fs").readFileSync(0,"utf8").trim().split("\n");if(s.some(x=>! /^(cli\.js|developer\.js|runtime\/[^\\]*|stdlib\/[^\\]*)$/.test(x)||x.split("/").includes("..")))process.exit(1)'
mkdir "$tmp/payload"; unzip -q "$tmp/package.zip" -d "$tmp/payload"
[[ -z $(find "$tmp/payload" -type l -print -quit) ]] || exit 1
node "$tmp/payload/cli.js" test
node "$tmp/payload/cli.js" --version | grep -Fx "Blure CLI v$v"
# Never replace active directory in place; unique generation for repair.
gen="$v-$(basename "$tmp")"; mv "$tmp/payload" "$root/versions/$gen"
if [[ -n $old ]]; then atomic previous "$old"; fi
atomic current "$gen"; rm -f "$root/disabled"
echo "Installed Blure $v"
