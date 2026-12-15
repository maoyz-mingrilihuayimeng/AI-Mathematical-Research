#!/bin/sh
# Run all published ES-001 checks with `lake env sh check.sh`.
set -eu
export LEAN_NUM_THREADS=1
out=.lake/build/lib/lean
# This builds and replays ES001, Period, Prescription, Density, SectionAudit
# and checks the eleven reports from SectionAudit. Stop on any failure.
sh ./check_sections.sh

# Audit the original minimum statement against the very same ES001.olean.
log=$(mktemp "${TMPDIR:-/tmp}/es001-audit.XXXXXX")
trap 'rm -f "$log"' EXIT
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
leanchecker --verbose Audit
echo 'Audit: kernel replay passed'
echo 'PASS: 6 ES-001 modules replayed; 15 declaration axiom reports checked.'
