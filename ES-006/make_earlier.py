"""Rebuild the supplementary positive witnesses (output on stdout).

The search is deliberately incomplete. Every returned divisor is subsequently
checked by exact arithmetic in verify.py. No primality assumption about a
composite cofactor, or probabilistic claim about the search, is required.
"""

import csv
import json
import sys
from math import gcd, isqrt, prod

from verify import BOUNDS, HERE

SMALL = [n for n in range(2, 1001) if all(n % d for d in range(2, isqrt(n) + 1))]


def split(n):
    # Split a residual block if a cheap deterministic gcd search succeeds.
    if n < 10**6 or pow(2, n - 1, n) == 1:
        return [n]
    u = v = 3
    acc = 1
    for i in range(1, 55001):
        u = (u * u + 1) % n
        v = ((v * v + 1) ** 2 + 1) % n
        acc = acc * (u - v) % n
        if i % 64 == 0:
            d = gcd(n, acc)
            if 1 < d < n:
                return split(d) + split(n // d)
            if d == n:
                break
    return [n]


def witness(p, m, extra):
    n = (p + m) // 4
    M = p * n
    blocks = [p]
    for q in SMALL:
        while n % q == 0:
            n //= q
            blocks.append(q)
    if n > 1:
        blocks.extend(split(n) if extra else [n])
    if prod(blocks) != M:
        raise ArithmeticError("block product mismatch")
    # One divisor per reached residue. For each block use exponents 0,1,2.
    residues = {1: 1}
    for f in blocks:
        for v, d in list(residues.items()):
            for t in [f, f * f]:
                residues.setdefault(v * t % m, d * t)
    return residues.get(-M % m)


def find(row):
    for extra in (False, True):
        for m in (3, 7, 11, 15, 23):
            for side in ("no", "yes"):
                d = witness(row[side]["p"], m, extra)
                if d:
                    return row["n"], side, m, d
    raise ValueError(f"No positive witness found in row {row['n']}")


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["n", "side", "shift", "d"])
    for lo, hi in zip(BOUNDS, BOUNDS[1:]):
        with (HERE / f"paired-{lo}-{hi}.jsonl").open() as src:
            for line in src:
                writer.writerow(find(json.loads(line)))
