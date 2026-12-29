#!/usr/bin/env bash
# Runs every automated check for the System Lands code. Run from the repo root.
set -u
fail=0
run() {
  echo "== $*"
  "$@" || fail=1
}
run stylua --check shared roblox tests tools
run selene shared roblox tests tools
run lune run tools/check-boundaries/main
run lune run tools/check-tags/main
run python3 tools/assets/test_upload.py
for spec in $(find tests -name '*_spec.luau' | sort); do
  run lune run "$spec"
done
run rojo build roblox/places/default.project.json --output /tmp/system-lands-check.rbxl
if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASSED"; else echo "SOME CHECKS FAILED"; fi
exit $fail
