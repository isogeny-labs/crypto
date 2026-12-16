"""Exact geometry witnesses over small prime fields and their quadratic extensions."""
from collections import Counter, defaultdict
from itertools import combinations, product

from sympy import Poly, isprime, symbols


class QuadraticField:
    def __init__(self, p):
        self.p = p
        self.n = next(n for n in range(2, p) if pow(n, (p - 1) // 2, p) == p - 1)
        coords = [divmod(x, p) for x in range(p * p)]
        self.mul = [
            [(b * d + self.n * a * c) % p + p * ((a * d + b * c) % p)
             for c, d in coords]
            for a, b in coords
        ]
        self.squares = [self.mul[x][x] for x in range(p * p)]
        self.neg = [(-b) % p + p * ((-a) % p) for a, b in coords]
        self.conjugate = [b + p * ((-a) % p) for a, b in coords]
        self.roots = defaultdict(list)
        for y, square in enumerate(self.squares):
            self.roots[square].append(y)

    def add(self, a, b):
        return (a + b) % self.p + self.p * ((a // self.p + b // self.p) % self.p)

    def inv(self, x):
        return self.mul[x].index(1)

    def eval(self, coefficients, x):
        value = 0
        for coefficient in reversed(coefficients):
            value = self.add(self.mul[value][x], coefficient)
        return value

    def dot(self, a, b):
        terms = [self.mul[x][y] for x, y in zip(a, b)]
        return sum(terms) % self.p + self.p * (sum(t // self.p for t in terms) % self.p)


def rref(rows, p, width):
    reduced = [list(row) for row in rows]
    pivots = []
    for column in range(width):
        pivot = next((i for i in range(len(pivots), len(reduced))
                      if reduced[i][column] % p), None)
        if pivot is None:
            continue
        at = len(pivots)
        reduced[at], reduced[pivot] = reduced[pivot], reduced[at]
        inverse = pow(reduced[at][column] % p, -1, p)
        reduced[at] = [x * inverse % p for x in reduced[at]]
        for i, row in enumerate(reduced):
            if i != at:
                reduced[i] = [(x - row[column] * y) % p for x, y in zip(row, reduced[at])]
        pivots.append(column)
    return reduced, pivots


def null_basis(rows, p, width):
    reduced, pivots = rref(rows, p, width)
    basis = []
    for free in range(width):
        if free in pivots:
            continue
        vector = [0] * width
        vector[free] = 1
        for i, pivot in enumerate(pivots):
            vector[pivot] = -reduced[i][free] % p
        basis.append(tuple(vector))
    return basis


def quartic_points(k, shift):
    # X^4 + X Z^3 + Y^3 Z + Y Z^3 + shift Z^4.
    p = k.p
    roots = defaultdict(list)
    for y in range(p * p):
        roots[k.add(k.mul[k.squares[y]][y], y)].append(y)
    return [(0, 1, 0)] + [
        (x, y, 1) for x in range(p * p)
        for y in roots[k.neg[k.add(k.add(k.squares[k.squares[x]], x), shift)]]
    ]


def projective_lines(p):
    return ([(1, a, b) for a, b in product(range(p), repeat=2)]
            + [(0, 1, a) for a in range(p)] + [(0, 0, 1)])


def conic_values(point, k):
    x, y, z = point
    return (k.squares[x], k.mul[x][y], k.mul[x][z],
            k.squares[y], k.mul[y][z], k.squares[z])


def line_product(a, b, p):
    return tuple(v % p for v in (a[0]*b[0], a[0]*b[1]+a[1]*b[0],
                                 a[0]*b[2]+a[2]*b[0], a[1]*b[1],
                                 a[1]*b[2]+a[2]*b[1], a[2]*b[2]))


def quartic_order(p, shift, first, second):
    # For this fixture w^3 - 2 has no root, so it is irreducible.
    assert all(x**3 % p != 2 for x in range(p))
    elements = list(product(range(p), repeat=3))

    def mul(a, b):
        coefficients = [0] * 5
        for i, x in enumerate(a):
            for j, y in enumerate(b):
                coefficients[i+j] += x * y
        return ((coefficients[0] + 2*coefficients[3]) % p,
                (coefficients[1] + 2*coefficients[4]) % p,
                coefficients[2] % p)

    histogram = Counter()
    for y in elements:
        cube = mul(mul(y, y), y)
        histogram[tuple((a + b) % p for a, b in zip(cube, y))] += 1
    third = 1
    for x in elements:
        square = mul(x, x)
        fourth = mul(square, square)
        values = [(-a - b) % p for a, b in zip(fourth, x)]
        values[0] = (values[0] - shift) % p
        third += histogram[tuple(values)]
    s1, s2, s3 = (p**i + 1 - count for i, count in enumerate((first, second, third), 1))
    a1 = -s1
    a2, rem2 = divmod(-s2 - a1*s1, 2)
    a3, rem3 = divmod(-s3 - a1*s2 - a2*s1, 3)
    assert rem2 == rem3 == 0
    order = 1 + a1*(1+p*p) + a2*(1+p) + a3 + p**3
    return third, order


def rational_line_sections(k, lines, shift):
    p = k.p
    t = symbols("t")
    ambient = ([(x, y, 1) for x, y in product(range(p), repeat=2)]
               + [(x, 1, 0) for x in range(p)] + [(1, 0, 0)])

    def normalize(vector):
        pivot = next(c for c in reversed(vector) if c)
        return tuple(c * pow(pivot, -1, p) % p for c in vector)

    for line in lines:
        u, v = [P for P in ambient if k.dot(line, P) == 0][:2]
        x, y, z = [a*t + b for a, b in zip(u, v)]
        restriction = Poly(x**4 + x*z**3 + y**3*z + y*z**3 + shift*z**4, t, modulus=p)
        assert not restriction.is_zero
        degree = restriction.degree()
        support = Counter()
        if degree < 4:
            support[normalize(u)] = 4 - degree
        for a in range(p):
            while restriction.degree() and restriction.eval(a) == 0:
                point = normalize(tuple((a*c+d) % p for c, d in zip(u, v)))
                support[point] += 1
                restriction = restriction.exquo(Poly(t-a, t, modulus=p))
        if restriction.degree() == 0:
            assert sum(support.values()) == 4
            yield support


def quartic_conic_witness(p, shift, require_full_rank_gain):
    k = QuadraticField(p)
    points = quartic_points(k, shift)
    rational = [point for point in points if all(x < p for x in point)]
    quadratic = {tuple(sorted((point, tuple(k.conjugate[x] for x in point))))
                 for point in points if point not in rational}
    # Squarefree finite projection discriminant suffices for smoothness, and
    # the partial derivative with respect to Z is 1 at the unique infinity.
    x = symbols("x")
    disc = Poly(-4 - 27 * (x**4 + x + shift)**2, x, modulus=p)
    if disc.gcd(disc.diff()).degree() != 0:
        return False
    third, order = quartic_order(p, shift, len(rational), len(points))
    primes = [r for r in range(5, order+1)
              if order % r == 0 and order % (r*r) != 0 and isprime(r)]
    if not primes:
        return False
    modulus = max(primes)

    sections = {line: frozenset(P for P in points if k.dot(line, P) == 0)
                for line in projective_lines(p)}
    for orbit in quadratic:
        assert sum(set(orbit) <= points_on_line for points_on_line in sections.values()) == 1

    complements = {}
    for line, support in sections.items():
        if len(support) == 4 and len(support.intersection(rational)) == 2:
            pair = tuple(sorted(support.difference(rational)))
            assert pair in quadratic
            complements[pair] = (line, support.intersection(rational))

    fully_split = [support for support in sections.values()
                   if len(support) == 4 and support.issubset(rational)]
    full_sections = list(rational_line_sections(k, sections, shift))
    assert all(set(section).issubset(rational) for section in full_sections)
    first_line = Counter(fully_split[0]) if fully_split else full_sections[0]
    line_differences = [
        [int(point in line) - first_line[point] for point in rational]
        for line in fully_split
    ]
    line_rank = len(rref(line_differences, modulus, len(rational))[1])
    full_differences = [[line[point] - first_line[point] for point in rational]
                        for line in full_sections]
    full_rank = len(rref(full_differences, modulus, len(rational))[1])
    monomials = {point: conic_values(point, k) for point in points}
    for (a, (line_a, a_bar)), (b, (line_b, b_bar)) in combinations(sorted(complements.items()), 2):
        if set(a) & set(b) or line_a == line_b or a_bar & b_bar:
            continue
        constraints = []
        for point in (a[0], b[0]):
            terms = monomials[point]
            constraints.extend(([t % p for t in terms], [t // p for t in terms]))
        basis = null_basis(constraints, p, 6)
        if len(basis) != 2:
            continue
        reference = line_product(line_a, line_b, p)
        assert all(sum(a*b for a,b in zip(row, reference)) % p == 0 for row in constraints)
        for t in range(p + 1):
            conic = (basis[1] if t == p else
                     tuple((v + t*w) % p for v, w in zip(*basis)))
            c0, c1, c2, c3, c4, c5 = conic
            determinant = (4*c0*c3*c5+c1*c2*c4-c0*c4**2-c3*c2**2-c5*c1**2)
            if determinant % p == 0:
                continue
            support = frozenset(point for point, terms in monomials.items()
                                if k.dot(conic, terms) == 0)
            if len(support) != 8:
                continue
            assert set(a+b) <= support
            remainder = support.difference(a+b)
            u = remainder.intersection(rational)
            if len(u) != 2:
                continue
            z = tuple(sorted(remainder.difference(u)))
            if z not in complements:
                continue
            line_z, z_bar = complements[z]
            row = [int(P in u) + first_line[P]
                   - int(P in a_bar) - int(P in b_bar) - int(P in z_bar) for P in rational]
            split_gain = bool(fully_split) and len(
                rref(line_differences + [row], modulus, len(rational))[1]) > line_rank
            full_gain = len(rref(full_differences + [row], modulus, len(rational))[1]) > full_rank
            if not (full_gain if require_full_rank_gain else split_gain):
                continue

            # Check divisor equality directly for (N * H)/(L_a * L_b * L_z).
            divisor = Counter(support)
            divisor.update(first_line)
            for line in (line_a, line_b, line_z):
                divisor.subtract(sections[line])
            assert all(divisor[P] == 0 for P in points if P not in rational)
            assert [divisor[P] for P in rational] == row and sum(row) == 0
            print(f"F{p} quartic shift {shift}: points {(len(rational), len(points), third)}, "
                  f"{len(quadratic)} quadratic places, {len(complements)} split complements, "
                  f"#J={order}, mod {modulus}")
            print(f"  distinct split rank {line_rank} -> {line_rank + split_gain}; "
                  f"all rationally supported rank {full_rank} -> {full_rank + full_gain}")
            print(f"  conic={conic}; quadratic supports={a,b,z}")
            print(f"  nonzero rational coefficients={[(P,c) for P,c in zip(rational,row) if c]}")
            return True
    return False


def signed_pencil_witnesses():
    x = symbols("x")
    results = {g: [] for g in (2, 3, 4)}
    for p in (7, 11, 13, 17, 19, 23, 29):
        k = QuadraticField(p)
        for g, a, b in product(results, (1, 2), (1, 2)):
            u = Poly(x**g + a, x, modulus=p)
            v = Poly(x + b, x, modulus=p)
            f = v**2 + u * Poly(x**(g + 1) + a*x + b, x, modulus=p)
            if u.gcd(f).degree() or f.gcd(f.diff()).degree():
                continue
            u_coeff, v_coeff, f_coeff = (
                [int(poly.nth(i)) % p for i in range(poly.degree() + 1)] for poly in (u, v, f)
            )
            ordinary_hits, signed_hits = 0, 0
            hits_from_fibres = 0
            for alpha in range(p, p * p):
                if alpha > k.conjugate[alpha]:
                    continue
                u_alpha = k.eval(u_coeff, alpha)
                if not u_alpha:
                    continue
                f_alpha, v_alpha = k.eval(f_coeff, alpha), k.eval(v_coeff, alpha)
                inverse = k.inv(u_alpha)
                ratio = k.mul[v_alpha][inverse]
                ratio_square = k.mul[f_alpha][k.squares[inverse]]
                y_case = k.roots[f_alpha] if f_alpha else []
                hits = [set(t for t in range(p) if k.add(v_alpha, k.mul[t][u_alpha]) == y)
                        for y in y_case]
                assert all(len(hit) <= 1 for hit in hits)
                count = sum(map(len, hits))
                if count:
                    assert (count == 2) == (ratio < p)
                ordinary_hits += count
                if count == 2:
                    t, tprime = (next(iter(hit)) for hit in hits)
                    assert t != tprime and (t + tprime + 2 * ratio) % p == 0
                    signed_hits += 1
                if ratio < p and 0 < ratio_square < p and any(y < p for y in k.roots[ratio_square]):
                    hits_from_fibres += 1
            bound = g*(g - 1) if u.gcd(u.diff()).degree() == 0 else 2*g*(g - 1)
            assert signed_hits == hits_from_fibres <= bound
            results[g].append((ordinary_hits, signed_hits))
    for g, counters in results.items():
        assert any(signed for _, signed in counters)
        print(f"Hyperelliptic genus {g}: {len(counters)} pencils, "
              f"{sum(raw for raw, _ in counters)} oriented hits, "
              f"{sum(signed for _, signed in counters)} signed recurrences, "
              f"maximum {max(signed for _, signed in counters)} in one pencil")


if __name__ == "__main__":
    assert quartic_conic_witness(13, 0, require_full_rank_gain=False)
    assert quartic_conic_witness(7, 3, require_full_rank_gain=True)
    signed_pencil_witnesses()
