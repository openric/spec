#!/usr/bin/env bash
#
# Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
# Email: johan@plainsailingisystems.co.za
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# The daily run's gate: the step "Every declared profile passes", taken from conformance.yml as it stands, against
# results written here and a stub of the service description. A declared profile that fails, is inconclusive or wrote
# no result turns the run red; a profile that is not declared never does. GitHub runs a step with "bash -e", as here.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT

awk '/^      - name: Every declared profile passes$/ {s=1; next}
     s && /^        run: \|$/ {r=1; next}
     r && /^      - / {exit}
     r {sub(/^          /, ""); print}' "$here/../../.github/workflows/conformance.yml" > "$work/step.sh"
grep -q 'exit $bad' "$work/step.sh" || { echo "FAIL: the gate step was not found in conformance.yml"; exit 1; }

# In place of the live service: whatever STUB holds.
mkdir "$work/bin"
printf '#!/bin/sh\ncat "$STUB"\n' > "$work/bin/curl"; chmod +x "$work/bin/curl"
echo '{"openric_conformance":{"profiles":[{"id":"core-discovery"},{"id":"round-trip-editing"}]}}' > "$work/declares.json"
: > "$work/nothing.json"

bad=0
try() { # expected exit, label, stub, then profile=verdict, or profile=none for no result
  local want=$1 label=$2 stub=$3 got=0; shift 3
  rm -rf "$work/run"; mkdir -p "$work/run/out"
  for pv in "$@"; do
    if [[ ${pv#*=} == none ]]; then echo "${pv%%=*}" >> "$work/run/out/no-result.txt"
    else printf '{"verdict":"%s"}' "${pv#*=}" > "$work/run/out/${pv%%=*}.json"; fi
  done
  (cd "$work/run" && PATH="$work/bin:$PATH" STUB="$work/$stub" bash -e "$work/step.sh") > "$work/log" 2>&1 || got=$?
  if [[ $got == "$want" ]]; then echo "ok   $label (exit $got)"; else echo "FAIL $label: exit $got, expected $want"; cat "$work/log"; bad=1; fi
}
try 0 "every declared profile passes"               declares.json core-discovery=pass round-trip-editing=pass-with-skips
try 0 "an undeclared profile fails"                 declares.json core-discovery=pass round-trip-editing=pass provenance-event=fail
try 1 "a declared profile fails"                    declares.json core-discovery=fail round-trip-editing=pass
try 1 "the last declared profile fails"             declares.json core-discovery=pass round-trip-editing=fail
try 1 "a declared profile is inconclusive"          declares.json core-discovery=pass round-trip-editing=inconclusive
try 1 "a declared profile wrote no result"          declares.json core-discovery=pass round-trip-editing=none
try 1 "a declared profile was never probed"         declares.json core-discovery=pass
try 1 "the service describes nothing"               nothing.json  core-discovery=pass round-trip-editing=pass
exit $bad
