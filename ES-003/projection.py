from collections import Counter, defaultdict
from fractions import Fraction as F
from itertools import combinations, product
from math import prod
from random import Random


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


rng = Random(1700023)
mods = [3, 5, 7, 11, 13]
P = lambda S: F(1, prod(mods[i] for i in S))
xs = list(product(*(range(p) for p in mods)))
# A label specifies one residue at every prime. Labels 0,1,2 are distinct at all coordinates.
sets = [s for k in range(1, 4) for s in combinations(range(len(mods)), k)]
stats = Counter()


def check(rows, k, z):
    block = defaultdict(lambda: [F(0), F(0)])
    valid = []
    baseline = F(0)
    for i, (l, S, b) in enumerate(rows):
        baseline += z[b] ** 2 * P(S)
        for j in range(1, len(S) + 1):
            for T in combinations(S, j):
                block[l, T][j < len(S)] += z[b] * P(S) / P(T)
    deltamax = max((G for F0, G in block.values()), default=F(0))
    local = F(0)
    local2 = F(0)
    fac = F(1)
    for l in range(3):
        t = F(0)
        for (a, T), (f, g) in block.items():
            if a != l:
                continue
            if f and g:
                stats["complete and incomplete"] += 1
            t += P(T) * (f + g) ** 2
            local2 += P(T) * (f * f + 2 * deltamax * f + deltamax * g)
        local += t
        fac *= 1 + t
    require(
        local <= local2 <= baseline * (1 + 9 * deltamax / min(z)),
        "check failed: local<=local2<=baseline*(1+9*deltamax/min(z))",
    )
    bykey = defaultdict(F)
    for C in combinations(rows, sum(k)):
        if tuple(sum(b == i for l, S, b in C) for i in range(len(k))) != k:
            continue
        if len(set(l for l, S, b in C)) != len(C):
            continue
        if len(set(q for l, S, b in C for q in S)) != sum(len(S) for l, S, b in C):
            continue
        valid.append(C)
        for subsets in product(
            *[[t for j in range(1, len(S) + 1) for t in combinations(S, j)] for l, S, b in C]
        ):
            key = tuple(sorted((q, l) for (l, S, b), T in zip(C, subsets) for q in T))
            bykey[key] += prod(P(S) / P(T) for (l, S, b), T in zip(C, subsets))
    major = sum(P([q for q, l in key]) * a * a for key, a in bykey.items())
    require(
        major * prod(t ** (2 * v) for t, v in zip(z, k)) <= fac,
        "check failed: major*prod(t**(2*v) for t,v in zip(z,k))<=fac",
    )
    denom = prod(mods)

    def val(x):
        return sum(
            prod(int(all(x[q] == l for q in S)) * int(1 / P(S)) - 1 for l, S, b in C)
            * (denom // prod(int(1 / P(S)) for l, S, b in C))
            for C in valid
        )

    ex = F(sum(val(x) ** 2 for x in xs), denom**3)
    require(ex <= major, "check failed: ex<=major")
    if valid:
        stats["nonempty"] += 1
    stats["verified"] += 1
    stats["exact points"] += len(xs)
    if valid and stats["nonempty"] == 1:
        print(
            "first test: exact",
            ex,
            "projection upper",
            major,
            "weighted upper",
            fac / prod(t ** (2 * v) for t, v in zip(z, k)),
        )


check(
    [(0, (0, 1), 0), (0, (0, 1, 2), 1), (1, (2, 3), 0), (1, (3, 4), 1), (2, (0, 3, 4), 1)],
    (1, 1),
    (F(3, 5), F(1, 2)),
)
for j in range(25):
    rows = [
        (l, S, rng.randrange(2)) for l in range(3) for S in rng.sample(sets, rng.randint(2, 5))
    ]
    check(rows, [(1, 0), (0, 1), (1, 1), (2, 0), (0, 2), (2, 1)][j % 6], (F(1, 3), F(2, 3)))
print(stats)
require(
    stats["complete and incomplete"] > 0, "check failed: stats['complete and incomplete']>0"
)
print("all checks passed")
