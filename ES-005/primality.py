"""Independent certificate reader. No probabilistic tests or order guesses."""

from collections import Counter
from math import gcd, isqrt


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def point_order(n, q, a, b, x, y):
    require(
        gcd(6 * (4 * a**3 + 27 * b * b), n) == 1,
        "check failed: gcd(6*(4*a**3 + 27*b*b), n) == 1",
    )

    def valid(P):
        if P is not None:
            u, v = P
            require(
                0 <= u < n and 0 <= v < n and (u**3 + a * u + b - v * v) % n == 0,
                "check failed: 0 <= u < n and 0 <= v < n and (u**3 + a*u + b - v*v) % n == 0",
            )
        return P

    def plus(P, R):
        if P is None:
            return R
        if R is None:
            return P
        u, v = P
        s, t = R
        if u == s and (v + t) % n == 0:
            return None
        if P == R:
            num, den = 3 * u * u + a, 2 * v
        else:
            num, den = t - v, s - u
        require(gcd(n, den) == 1, "check failed: gcd(n, den) == 1")
        slope = num * pow(den, -1, n) % n
        h = (slope * slope - u - s) % n
        return valid((h, ((u - h) * slope - v) % n))

    P = valid((x, y))
    R = P
    for bit in bin(q)[3:]:
        R = plus(R, R)
        if bit == "1":
            R = plus(R, P)
    require(R is None, "check failed: R is None")


def prove(roots, table):
    seen = set()
    counts = Counter()

    def verify(n):
        require(type(n) is int and n >= 2, "check failed: type(n) is int and n >= 2")
        if n in seen:
            return
        if n <= 10**10:
            require(
                all(n % k for k in range(2, isqrt(n) + 1)),
                "check failed: all(n%k for k in range(2, isqrt(n)+1))",
            )
            counts["trial"] += 1
        else:
            q, *vs = table[str(n)]
            require(
                2 <= q < n and (q - 1) ** 2 > 4 * n,
                "check failed: 2 <= q < n and (q-1)**2 > 4*n",
            )
            verify(q)
            if len(vs) == 1:
                (a,) = vs
                require(
                    gcd(a - 1, n) == 1 and pow(a, q, n) == 1,
                    "check failed: gcd(a-1,n) == 1 and pow(a,q,n) == 1",
                )
                counts["multiplicative"] += 1
            else:
                point_order(n, q, *vs)
                counts["elliptic"] += 1
        seen.add(n)

    for n in roots:
        verify(n)
    require(
        set(table) == {str(n) for n in seen if n > 10**10},
        "check failed: set(table) == {str(n) for n in seen if n > 10**10}",
    )
    return dict(counts)
