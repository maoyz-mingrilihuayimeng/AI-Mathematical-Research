#!/bin/sh
# Run with `lake env sh check_sections.sh` from ES-001/lean.
# Build from source, check the statements, then replay the new project modules.
set -eu
export LEAN_NUM_THREADS=1
out=.lake/build/lib/lean
mkdir -p "$out"
log=$(mktemp "${TMPDIR:-/tmp}/sections.XXXXXX")
trap 'rm -f "$log"' EXIT
lean --version
for name in ES001 Period Prescription Density SectionAudit; do
    if ! lean -j1 -o "$out/$name.olean" "$name.lean" >"$log" 2>&1; then
        cat "$log" >&2
        exit 1
    fi
    cat "$log"
    echo "$name: compiled"
done
for name in ES001.period19 ES001.no_period_1444 ES001.progression ES001.prescribed_many \
            ES001.prescribed_infinite ES001.minima_unbounded SectionAudit.collision \
            SectionAudit.counts SectionAudit.quantitative SectionAudit.infinitely_many \
            SectionAudit.unbounded; do
    expected="'$name' depends on axioms: [propext, Classical.choice, Quot.sound]"
    if ! grep -Fxq "$expected" "$log"; then
        echo "Unexpected axiom report: $name" >&2
        exit 1
    fi
done
for name in ES001 Period Prescription Density SectionAudit; do
    leanchecker --verbose "$name"
    echo "$name: kernel replay passed"
done
echo 'PASS: Section 4 counts and collision; Section 5 reduction conditional on ShiftedFormInput.'
