"""Emit small-field square-map fixtures, up to scaling and target negation."""

for p in (5, 7, 11, 13):
    seen = set()
    for a in range(p):
        for x in range(p):
            for y in range(1, (p + 1) // 2):
                curve_b = (y*y - x*x*x - a*x) % p
                if (4*a*a*a + 27*curve_b*curve_b) % p == 0:
                    continue
                orbit = frozenset(
                    (a*k**4 % p, curve_b*k**6 % p, x*k*k % p,
                     min(y*k**3 % p, -y*k**3 % p))
                    for k in range(1, p)
                )
                if orbit in seen:
                    continue
                seen.add(orbit)
                for base_degree in (5, 8):
                    print(p, a, curve_b, x, y, base_degree, sep=",")
