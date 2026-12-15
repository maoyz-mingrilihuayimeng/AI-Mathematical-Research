"""Standalone check of paired primes. Checks the original rows and supplementary earlier.csv witnesses."""

import csv
import json
from collections import Counter
from itertools import product
from math import gcd, isqrt, prod
from pathlib import Path


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


HERE = Path(__file__).resolve().parent
M = 14186404213581600
P = 36506498164594928870400
BOUNDS = (0, 12, 512, 1024, 1536, 2065)


def prime(n, proof):
    require(type(n) is int and n > 1, "check failed: type(n) is int and n > 1")
    if n < 20000:
        require(
            all(n % d for d in range(2, isqrt(n) + 1)),
            "check failed: all(n % d for d in range(2, isqrt(n)+1))",
        )
        return
    g, factors = proof["g"], proof["fs"]
    require(
        prod(factors) == n - 1 and pow(g, n - 1, n) == 1,
        "check failed: prod(factors) == n-1 and pow(g, n-1, n) == 1",
    )
    for q in set(factors):
        require(1 < q < n, "check failed: 1 < q < n")
        prime(q, proof["sub"].get(str(q)))
        require(
            gcd(n, pow(g, (n - 1) // q, n) - 1) == 1,
            "check failed: gcd(n, pow(g, (n-1)//q, n)-1) == 1",
        )


def survivors():
    with (HERE / "input38.csv").open(newline="") as f:
        rows = list(csv.DictReader(f))
    require(
        len({int(r["n"]) for r in rows}) == len(rows) == 2325,
        "check failed: len({int(r['n']) for r in rows}) == len(rows) == 2325",
    )
    out, used = [], Counter()
    for row in rows:
        n = int(row["n"])
        require(
            0 < n < P and gcd(n, P) == 1 and n % M == int(row["base"]),
            "check failed: 0 < n < P and gcd(n, P) == 1 and n % M == int(row['base'])",
        )
        require(
            n % 59 == 38 and n % 29 == 28 and n % 60 == 1,
            "check failed: n % 59 == 38 and n % 29 == 28 and n % 60 == 1",
        )
        # Work from the defining divisibilities, not the exported hit flags.
        rules = [
            (n + 257) % 329987 == 0,
            (n + 15520679) % 12312120 == 0,
            (n + 385999) % 67106600 == 0,
        ]
        require(sum(rules) <= 1, "check failed: sum(rules) <= 1")
        if any(rules):
            used[rules.index(True)] += 1
        else:
            out.append(n)
    require(
        used == {0: 85, 1: 53, 2: 122} and len(out) == 2065,
        "check failed: used == {0:85, 1:53, 2:122} and len(out) == 2065",
    )
    require(len({n % M for n in out}) == 17, "check failed: len({n%M for n in out}) == 17")
    return sorted(out)


def verify_pair(row, n):
    require(
        row["n"] == n and row["yes"]["p"] != row["no"]["p"],
        "check failed: row['n'] == n and row['yes']['p'] != row['no']['p']",
    )
    for side in ("yes", "no"):
        v = row[side]
        p, j = v["p"], v["j"]
        require(
            type(j) is int and j >= 0 and p == n + j * P,
            "check failed: type(j) is int and j >= 0 and p == n + j*P",
        )
        prime(p, v["cert"][str(p)])
        require(
            p % 24 == 1 and p % 59 == 38 and p % 29 == 28,
            "check failed: p % 24 == 1 and p % 59 == 38 and p % 29 == 28",
        )
        require(
            all(pow(q, (p - 1) // 2, p) == p - 1 for q in (11, 23)),
            "check failed: all(pow(q,(p-1)//2,p) == p-1 for q in (11,23))",
        )
        t, rem = divmod(p + 59, 1740)
        require(rem == 0 and t % 59 == 42, "check failed: rem == 0 and t % 59 == 42")
        x, y, z = v["xyz"]
        require(
            all(type(i) is int and i > 0 for i in (x, y, z)),
            "check failed: all(type(i) is int and i > 0 for i in (x,y,z))",
        )
        require(
            4 * x * y * z == p * (x * y + x * z + y * z),
            "check failed: 4*x*y*z == p*(x*y+x*z+y*z)",
        )
        if side == "yes":
            require(
                4 * x - p == 59 and t % 41 == 0 and (t // 41) % 59 == 37,
                "check failed: 4*x-p == 59 and t%41 == 0 and (t//41)%59 == 37",
            )
        else:
            require(
                4 * x - p > 0 and 4 * x - p != 59, "check failed: 4*x-p > 0 and 4*x-p != 59"
            )
            prime(t, v["cert"][str(t)])
            N = p * ((p + 59) // 4)
            fs = [p, 3, 5, 29, t]
            require(
                prod(fs) == N and len(set(fs)) == 5 and gcd(N, 59) == 1,
                "check failed: prod(fs)==N and len(set(fs))==5 and gcd(N,59)==1",
            )
            # Enumerate every positive divisor of N squared, not just a search prefix.
            residues = {prod(d) % 59 for d in product(*[(1, q, q * q) for q in fs])}
            require(
                (-N) % 59 == 52 and residues == set(range(1, 59)) - {52},
                "check failed: (-N)%59 == 52 and residues == set(range(1, 59)) - {52}",
            )
    return 4 * row["no"]["xyz"][0] - row["no"]["p"], len(residues)


def main():
    require(
        P == M * 32 * 29 * 47 * 59 and P % 1740 == 0 and gcd(P, 41) == 1,
        "check failed: P == M*32*29*47*59 and P%1740==0 and gcd(P,41)==1",
    )
    expected = survivors()
    shifts, sizes = Counter(), Counter()
    ps = set()
    with (HERE / "earlier.csv").open(newline="") as f:
        earlier = list(csv.DictReader(f))
    require(len(earlier) == len(expected), "check failed: len(earlier) == len(expected)")
    for lo, hi in zip(BOUNDS, BOUNDS[1:]):
        with (HERE / f"paired-{lo}-{hi}.jsonl").open() as f:
            i = lo
            for line in f:
                require(i < hi, "check failed: i < hi")
                row = json.loads(line)
                m, size = verify_pair(row, expected[i])
                # A constructive check of the scope limitation, one row per pair.
                early = earlier[i]
                require(
                    int(early["n"]) == row["n"] and early["side"] in ("yes", "no"),
                    "check failed: int(early['n']) == row['n'] and early['side'] in ('yes', 'no')",
                )
                p = row[early["side"]]["p"]
                shift, d = int(early["shift"]), int(early["d"])
                require(
                    shift in (3, 7, 11, 15, 23) and d > 0,
                    "check failed: shift in (3, 7, 11, 15, 23) and d > 0",
                )
                x = (p + shift) // 4
                N = p * x
                require(
                    4 * x == p + shift and (N * N) % d == 0,
                    "check failed: 4*x == p+shift and (N*N) % d == 0",
                )
                y, a = divmod(N + d, shift)
                z, b = divmod(N + N * N // d, shift)
                require(
                    a == b == 0
                    and min(y, z) > x
                    and 4 * x * y * z == p * (x * y + y * z + z * x),
                    "check failed: a == b == 0 and min(y, z) > x and 4*x*y*z == p*(x*y+y*z+z*x)",
                )
                shifts[m] += 1
                sizes[size] += 1
                ps.update(row[s]["p"] for s in ("yes", "no"))
                i += 1
            require(i == hi, "check failed: i==hi")
    require(
        len(ps) == 4130 and sum(sizes.values()) == 2065,
        "check failed: len(ps)==4130 and sum(sizes.values())==2065",
    )
    print("verified 2065/2065 pairs on 17 base classes; 4130 distinct primes; P", P)
    print("PASS: each pair has at least one member with an earlier solution.")
    print(
        "square-divisor set sizes",
        dict(sizes),
        "other shifts",
        len(shifts),
        "most frequent",
        shifts.most_common(4),
    )


if __name__ == "__main__":
    main()
