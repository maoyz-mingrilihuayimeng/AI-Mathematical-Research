#!/bin/sh
# Run from this directory with `lake env sh check.sh`, after fetching Mathlib.
set -eu
export LEAN_NUM_THREADS=1
out=.lake/build/lib/lean
mkdir -p "$out"
log=$(mktemp "${TMPDIR:-/tmp}/es001-audit.XXXXXX")
trap 'rm -f "$log"' EXIT
lean --version
lean -j1 -o "$out/ES001.olean" ES001.lean
echo 'ES001.lean: compiled'
if ! lean -j1 -o "$out/Audit.olean" Audit.lean >"$log" 2>&1; then
    cat "$log" >&2
    exit 1
fi
cat "$log"
for name in ES001.obstruction ES001.counterexample ES001Audit.statement ES001Audit.no_uniform_159; do
    expected="'$name' depends on axioms: [propext, Classical.choice, Quot.sound]"
    if ! grep -Fxq "$expected" "$log"; then
        echo "Unexpected axiom report for $name (see Audit.lean)" >&2
        exit 1
    fi
done
# Replay this project's two modules against their imports, one at a time.
leanchecker --verbose ES001
leanchecker --verbose Audit
echo 'PASS: Lean statements, axiom reports and both module replays.'
