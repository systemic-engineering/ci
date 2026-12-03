#!/usr/bin/env bash
# rust-nix-check.yml: a caller can turn the Coverage step off with
# `coverage: false`, for a repo whose own flake checks hold coverage as a
# per-crate ledger (100% or a named skip) instead of one --fail-under-lines
# number (prism, standing-002 rule 3). The default stays on, so callers that
# pass nothing keep today's behaviour.
set -euo pipefail
cd "$(dirname "$0")/.."
wf=.github/workflows/rust-nix-check.yml
fail=0

input=$(awk '/^      coverage:$/{f=1} f&&/^      [a-z_]+:$/&&!/coverage:$/{exit} f' "$wf")
if [ -z "$input" ]; then
  echo "FAIL: no 'coverage' input in $wf" >&2; fail=1
else
  echo "$input" | grep -q 'type: boolean' || { echo "FAIL: 'coverage' is not a boolean" >&2; fail=1; }
  echo "$input" | grep -q 'default: true' || { echo "FAIL: 'coverage' does not default to true" >&2; fail=1; }
fi

step=$(awk '/- name: Coverage$/{f=1;print;next} f&&/- name:/{exit} f' "$wf")
echo "$step" | grep -q 'if: \${{ inputs.coverage }}' || { echo "FAIL: the Coverage step does not read inputs.coverage" >&2; fail=1; }

[ "$fail" -eq 0 ] && echo "PASS: coverage can be turned off, on by default"
exit "$fail"
