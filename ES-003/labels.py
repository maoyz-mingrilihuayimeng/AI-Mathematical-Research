from collections import Counter, defaultdict
from fractions import Fraction as F
from itertools import combinations
from math import gcd, isqrt, prod


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def primes(n):
    for i in range(3, n, 2):
        if all(i % a for a in range(2, isqrt(i) + 1)):
            yield i


def myrows(J):
    Q = prod(J)
    L = min(J)
    limit = isqrt(L) if len(J) == 1 else min(L // 3, 143)
    rows = []
    for m in range(3, limit + 1, 2):
        for r in range(2, (m + 1) // 2):
            if gcd(m, r) != 1:
                continue
            s = -Q * r % m
            if s < 2 or r * s >= m or gcd(r, s) != 1:
                continue
            for j in range(2):
                f = (m, 1) if j == 0 else (1, m)
                rows.append((f, (j, m), r, s, (Q * r + s) // m, "d"))
    for k in range(3, (limit // 2) + 1):
        for s in range(2, (limit // k) + 1):
            if gcd(k, s) != 1:
                continue
            r = -s * pow(Q, -1, k) % k
            m = (Q * r + s) // k
            if r < 2 or m % 2 == 0 or gcd(r, s) > 1:
                continue
            for j in range(2):
                f = (s, k) if j == 0 else (k, s)
                rows.append((f, (j, m), r, s, k, "c"))
    return rows


ps = list(primes(820))
ps = [p for p in ps if 271 < p < 790][::3]
allrows = {}
stats = Counter()
examples = {}
potential = defaultdict(set)
for h in (1, 2, 3):
    for J in combinations(ps, h):
        if max(J) > min(J) ** 2:
            continue
        Q = prod(J)
        rows = myrows(J)
        g = Counter((l, jm[0]) for l, jm, *_ in rows)
        keep = []
        for lab, (j, m), r, s, k, mode in rows:
            if g[lab, j] > 1:
                require(mode == "d", "check failed: mode=='d'")
                stats["direct repeats"] += 1
                continue
            a, b = lab
            require(
                m * k == Q * r + s and gcd(Q * r, s) == 1 and gcd(m, 4 * r * s * Q) == 1,
                "check failed: m*k==Q*r+s and gcd(Q*r,s)==1 and gcd(m,4*r*s*Q)==1",
            )
            for q in J:
                w = (-a * pow(b, -1, q)) % q
                require(
                    w == (-m if j == 0 else -pow(m, -1, q)) % q,
                    "check failed: w==(-m if j==0 else -pow(m,-1,q))%q",
                )
                potential[q, w].add(lab)
            keep.append((lab, (j, m), r, s, k, mode))
            stats["rows"] += 1
        allrows[J] = keep
seen = {}
full = defaultdict(list)
for J, rows in allrows.items():
    Q = prod(J)
    for lab, (j, m), r, s, k, mode in rows:
        a, b = lab
        coords = tuple((q, (-a * pow(b, -1, q)) % q) for q in J)
        if len(J) > 1 and any(len(potential[key]) > 1 for key in coords):
            stats["deleted multi"] += 1
            for q, c in coords:
                for A, B in potential[q, c]:
                    if (a, b) != (A, B):
                        require(
                            (a * B - b * A) % q == 0 and a * B != b * A,
                            "check failed: (a*B-b*A)%q==0 and a*B!=b*A",
                        )
                        examples.setdefault(
                            "endpoint collision", (J, q, (a, b), (A, B), a * B - b * A)
                        )
            continue
        for z in coords:
            require(
                seen.setdefault(z, lab) == lab, "check failed: seen.setdefault(z,lab)==lab"
            )
        full[J, lab].append((j, m, r, s, k))
        if len(J) > 1:
            stats["kept multi"] += 1
        d = 4 * Q * r * s
        n = (-m if j == 0 else -pow(m, -1, d)) % d + d**3
        N = (n + m if j == 0 else m * n + 1) // 4
        den = (
            (N, n * N * k // (Q * r), n * N * k // s)
            if j == 0
            else (N * k // (Q * r), N * k // s, n * N)
        )
        require(
            den[0] < den[1] < den[2] and sum(F(1, z) for z in den) == F(4, n),
            "check failed: den[0]<den[1]<den[2] and sum(F(1,z) for z in den)==F(4,n)",
        )
        stats["exact denominators"] += 1
for (J, lab), rows in full.items():
    require(len(rows) <= 2, "check failed: len(rows)<=2")
    if len(rows) == 2:
        (i, m, r, s, k), (j, M, R, S, K) = sorted(rows)
        require(
            i == 0 and j == 1 and (s, k) == (K, S),
            "check failed: i==0 and j==1 and (s,k)==(K,S)",
        )
        stats["swapped"] += 1
print(stats)
print(examples)
require(
    examples and stats["kept multi"] and stats["swapped"],
    "check failed: examples and stats['kept multi'] and stats['swapped']",
)
print("all checks passed")
