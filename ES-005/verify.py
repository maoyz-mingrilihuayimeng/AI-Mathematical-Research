"""Independent reader for the type-I-only prefix certificates. No search imports."""

import json
import sys
from collections import Counter
from math import gcd, prod
from pathlib import Path

from primality import prove

HERE = Path(__file__).resolve().parent


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def all_pairs(p, m, fs):
    x = (p + m) // 4
    require(
        4 * x == p + m and prod(fs) == x and gcd(p * x, m) == 1,
        "check failed: 4*x == p+m and prod(fs) == x and gcd(p*x,m) == 1",
    )
    M = p * x
    divisors = [1]
    for q, e in Counter([p] + fs).items():
        divisors = [w * q**j for w in divisors for j in range(2 * e + 1)]
    ans = set()
    for d in divisors:
        if d > M or (M + d) % m:
            continue
        y, r = divmod(M + d, m)
        z, s = divmod(M + M * M // d, m)
        require(r == s == 0 and x < y <= z, "check failed: r == s == 0 and x < y <= z")
        require(
            4 * x * y * z == p * (x * y + x * z + y * z),
            "check failed: 4*x*y*z == p*(x*y+x*z+y*z)",
        )
        ans.add((y, z))
    return ans, len(divisors)


def step(p, x, Y):
    den = 4 * x * Y - p * (x + Y)
    if den <= 0:
        return None
    Z, rem = divmod(p * x * Y, den)
    if rem or min(Y, Z) < x:
        return None
    require(
        4 * x * Y * Z == p * (x * Y + x * Z + Y * Z),
        "check failed: 4*x*Y*Z == p*(x*Y+x*Z+Y*Z)",
    )
    return Z


def verify(path, full=False):
    obj = json.loads(path.read_text())
    p, q, r, A, a, N = (obj[s] for s in ("p", "q", "r", "A", "a", "length"))
    roots = [p, 3, q, r, A, *obj["x3"], *obj["x7"]]
    require(
        q % 11 == r % 11 in (2, 6) and A % 11 == 1,
        "check failed: q%11 == r%11 in (2,6) and A%11 == 1",
    )
    require(
        p == 12 * q * r * A - 11 and p % 24 == 1 and p > 11 + 4 * N,
        "check failed: p == 12*q*r*A-11 and p%24 == 1 and p>11+4*N",
    )
    require(
        obj["M"] > 0 and 0 <= obj["u"] < obj["M"] and A == obj["u"] + obj["t"] * obj["M"],
        "check failed: obj['M']>0 and 0<=obj['u']<obj['M'] and A==obj['u']+obj['t']*obj['M']",
    )
    counts = prove(roots, obj["proof"])
    require(N == 22 and len(str(p)) == 142, "check failed: N == 22 and len(str(p)) == 142")
    require((q, r, a) == (79, 101, 229215), "check failed: (q, r, a) == (79, 101, 229215)")
    sizes = []
    for m in (3, 7):
        f = obj["x" + str(m)]
        require(
            all(pow(l, m // 2, m) == 1 for l in f + [p]),
            "check failed: all(pow(l,m//2,m)==1 for l in f+[p])",
        )
        sol, size = all_pairs(p, m, f)
        require(not sol, "check failed: not sol")
        sizes.append(size)
    start, size = all_pairs(p, 11, [3, q, r, A])
    require(
        len(start) == 3 * len({q, r}) and all(y % p and z % p == 0 for y, z in start),
        "check failed: len(start)==3*len({q,r}) and all(y%p and z%p==0 for y,z in start)",
    )
    ratios = {(y // gcd(y, z), z // gcd(y, z)) for y, z in start}
    c = 3 if q % 11 == 2 else 1
    require(
        ratios
        == {(c * u, 3 // c * p * d * v) for d in (q, r) for u, v in ((1, 1), (A, 1), (1, A))},
        "check failed: ratios=={(c*u,3//c*p*d*v) for d in (q,r) for u,v in ((1,1),(A,1),(1,A))}",
    )
    x = (p + 11) // 4
    options = {b for pair in start for b in pair}
    require(len(options) == 12, "check failed: len(options) == 12")
    lengths = {}
    for Y in options:
        require(step(p, x, Y), "check failed: step(p,x,Y)")
        for j in range(1, N + 1):
            if not step(p, x + j, Y):
                lengths[Y] = j
                break
        else:
            raise AssertionError(("extends past claimed endpoint", Y))
    require(
        Counter(lengths.values()) == Counter({1: len(options) - 1, N: 1}),
        "check failed: Counter(lengths.values())==Counter({1:len(options)-1,N:1})",
    )
    Y = next(y for y, n in lengths.items() if n == N)
    k = (a * p + 1) // 4
    require(Y == p * k and 4 * k == a * p + 1, "check failed: Y==p*k and 4*k==a*p+1")
    H = (11 * a - 1) // 4
    require(H == r * (3 // c * q) ** 2, "check failed: H==r*(3//c*q)**2")
    require(
        (Y // gcd(Y, step(p, x, Y)), step(p, x, Y) // gcd(Y, step(p, x, Y)))
        == (3 // c * p * q, c * A),
        "check failed: (Y//gcd(Y,step(p,x,Y)),step(p,x,Y)//gcd(Y,step(p,x,Y)))==(3//c*p*q,c*A)",
    )
    for j in range(N + 1):
        L = H + j * a
        Z = step(p, x + j, Y)
        require(
            (Z is not None) == (k * k % L == 0) == ((x + j) ** 2 % L == 0) == (j < N),
            "check failed: (Z is not None)==(k*k%L==0)==((x+j)**2%L==0)==(j<N)",
        )
        if j < N:
            require(
                Z * L == k * (x + j) and Z % p != 0, "check failed: Z*L==k*(x+j) and Z%p!=0"
            )
        if full:
            print("step", j, "m", 11 + 4 * j, "L", L, "k^2 mod L", k * k % L, "Z", Z)
    require(
        ((c * A - 15 * (3 // c * q)) ** 2) % (H + a) == 0,
        "check failed: ((c*A-15*(3//c*q))**2)%(H+a)==0",
    )
    print(path.name, "p", p, "proof", counts, "divisors 3,7,11", sizes + [size])
    print(
        "Type I at 11",
        len(start),
        "lengths",
        sorted(Counter(lengths.values()).items()),
        "next",
        11 + 4 * N,
        "k^2 mod L",
        k * k % (H + N * a),
    )
    if full:
        print("Y", Y)
    return p, N, Y


if __name__ == "__main__":
    verify(HERE / "first22.json", "--full" in sys.argv)
    print("PASS: one common denominator for shifts 11 through 95; it fails at 99.")
