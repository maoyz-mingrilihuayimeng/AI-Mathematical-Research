"""Independent check of the k=1 slice and the first replacement indices."""

from math import gcd, isqrt

from verify import index, prime


def divisors(n):
    for d in range(1, isqrt(n) + 1):
        if n % d == 0:
            yield d
            if d * d != n:
                yield n // d


def strict(p):
    for b in range(1, (1 + isqrt(1 + 4 * p)) // 4 + 1):
        for m in divisors(p + b):
            if (m + 1) % (4 * b):
                continue
            v = (p + b) // m
            if v <= b or gcd(b, v) > 1:
                continue
            a = (m + 1) // (4 * b)
            den = (a * b * v, p * a * b, p * a * v)
            if index(p, den)[0] != 2:
                raise ValueError("wrong type")
            return True
    return False


def hits(p, n):
    M = 4 * n * p + 1
    for d in divisors(M):
        if d * d >= M or d % 4 != 3:
            continue
        x = (d + 1) // 4
        if x * x % n:
            continue
        e = M // d
        y = (e + 1) // 4
        if (e + 1) % 4 or x * y % n or gcd(x, y) ** 2 % n:
            raise ValueError("bad factor pair")
        den = x * y // n, p * x, p * y
        k, rem = divmod(n, gcd(x, y))
        if rem or k <= 1 or n % (k * k) or index(p, den)[0] != 2:
            raise ValueError("replacement failed")
        yield den


if __name__ == "__main__":
    expected = [
        (409, 4),
        (577, 4),
        (5569, 4),
        (9601, 4),
        (23929, 4),
        (83449, 8),
        (102001, 16),
        (329617, 8),
        (712321, 4),
    ]
    count = 0
    misses = []
    for p in range(25, 1000001, 24):
        if not prime(p):
            continue
        count += 1
        if strict(p):
            continue
        for n in range(1, 17):
            solutions = list(hits(p, n))
            if solutions:
                print("p =", p, "first n =", n, "solutions:", solutions)
                misses.append((p, n))
                break
        else:
            raise ValueError(("no replacement found", p))
    if count != 9732 or misses != expected:
        raise ValueError((count, misses))
    print("PASS: 9732 primes through 10^6; nine k=1 misses, each covered by n <= 16.")
