"""Exact, offline checks for the two finite certificates in ES-001.

Run with Python 3.9+. No probabilistic primality tests and no reliance on
Python assertions. The analytic theorem in Section 5 is not tested here.
"""

from collections import Counter
from math import gcd, isqrt, prod

R = 9_349_928_570_761
C_FACTORS = (1153, 3373, 601039)
ROOTS = (
    1, 3, 3, 1, 9, 10, 5, 5, 4, 5,
    1, 9, 1, 14, 19, 4, 14, 23, 19, 31,
    38, 23, 18, 9, 14, 48, 36, 8, 36, 18,
    16, 48, 26, 49, 39, 8, 10, 1, 26, 22,
)
PERIOD_CASES = (
    (21169, (67, 79), (5, 11, 2036939), 3),
    (47161, (13, 907), (5, 111207997), 0),
)


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def prime(n):
    if n < 2 or n % 2 == 0:
        return n == 2
    return all(n % d for d in range(3, isqrt(n) + 1, 2))


def check_family(r, factors):
    require(prime(r) and r % 12 == 1, f'invalid prime root {r}')
    require(4 * prod(factors) == r + 3, 'incorrect factorization of (r+3)/4')
    require(all(prime(q) and q % 3 == 1 for q in factors), 'invalid factor of c')
    require(r % 24 == 1, 'unexpected residue modulo 24')


def check_obstructions(r, roots):
    # An invertible square mod A has Jacobi symbol +1. Apply Section 2.
    shifts = range(3, 163, 4)
    require(len(roots) == len(shifts), 'incomplete or oversized witness table')
    for a, u in zip(shifts, roots):
        require(gcd(u, a) == 1 and (u*u - r) % a == 0, f'bad root at A={a}')


def check_identity(r, x, y, z):
    require(min(x, y, z) > 0, 'nonpositive denominator')
    require(4*x*y*z == r*r*(x*y + x*z + y*z), 'unit fractions do not sum to 4/r^2')


def verify_minimum():
    check_family(R, C_FACTORS)
    check_obstructions(R, ROOTS)
    require((R + 1) % 163 == 0, '163 does not divide r+1')
    x = (R*R + 163) // 4
    require(4*x - R*R == 163, 'wrong shift')
    y = R*x*((R+1)//163)
    z = R*y
    check_identity(R, x, y, z)
    return x, y, z


def pairs_at_19(r, x_factors):
    x = (r*r + 19) // 4
    require(4*x == r*r + 19, 'invalid x')
    require(prod(x_factors) == x and all(map(prime, x_factors)), 'invalid x factors')
    m = r*r*x
    require(gcd(m, 19) == 1, 'divisor criterion requires coprimality')
    # check_family has already certified r. Enumerate every divisor of m^2.
    divisors = [1]
    for q, e in Counter((r, r, *x_factors)).items():
        divisors = [d * q**j for d in divisors for j in range(2*e + 1)]
    pairs = set()
    for d in divisors:
        if d > m or (m+d) % 19:
            continue
        y = (m+d)//19
        z, rem = divmod(m + m*m//d, 19)
        require(rem == 0 and y <= z, 'bad complementary divisor')
        check_identity(r, x, y, z)
        pairs.add((y, z))
    return pairs


def verify_period():
    counts = []
    for r, c_factors, x_factors, expected in PERIOD_CASES:
        check_family(r, c_factors)
        require(r % 1444 == 953, 'wrong residue class')
        count = len(pairs_at_19(r, x_factors))
        require(count == expected, f'unexpected count for {r}')
        counts.append(count)
    require(counts == [3, 0], 'missing period collision')
    return counts


if __name__ == '__main__':
    x, y, z = verify_minimum()
    counts = verify_period()
    print(f'PASS  r={R}: family membership and 40 square-root witnesses (A=3,...,159)')
    print(f'PASS  A=163: exact identity with x={x}, y={y}, z={z}')
    print(f'PASS  A=19: unordered pair counts for 21169 and 47161: {counts}')
    print('Finite certificates only. See the manuscript for the lemma and infinite family.')
