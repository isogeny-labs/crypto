"""Exact teaching-fixture checks for the accompanying research note."""
from collections import defaultdict
from itertools import combinations
from math import isqrt

from sympy import Matrix, Poly, Rational, isprime, sqrt, symbols


X, T = symbols("x t")


def character(value, p):
    return {0: 0, 1: 1, p - 1: -1}[pow(value % p, (p - 1) // 2, p)]


def prime_field_trace_fixture():
    p, ell = 127, 1028893
    coefficients = (31, 89, 73, 48, 91, 41, 123, 1)
    f = sum(c * X**i for i, c in enumerate(coefficients))
    fp = Poly(f, X, modulus=p)
    assert fp.gcd(fp.diff()).degree() == 0 and isprime(ell)

    power = Poly(1, X, modulus=p)
    for _ in range((p - 1) // 2):
        power *= fp
    hw = Matrix(3, 3, lambda i, j: int(power.nth(p * (i + 1) - (j + 1))) % p)
    residues = Poly((Matrix.eye(3) - T * hw).det(), T, modulus=p)
    assert tuple(int(residues.nth(i)) % p for i in (1, 2, 3)) == (1, 84, 46)

    a1 = sum(character(fp.eval(x), p) for x in range(p))
    assert a1 == 1
    constant = p**3 + 1 + (p**2 + 1) * a1
    c_bound = isqrt(400 * p**3)
    candidates = []
    for b in range(-15 * p, 15 * p + 1):
        if b % p != residues.nth(2) % p:
            continue
        # Since 2*c_bound < ell, only one integer in this interval can work.
        assert 2 * c_bound < ell
        c = (-(constant + (p + 1) * b) + c_bound) % ell - c_bound
        if c > c_bound or c % p != residues.nth(3) % p:
            continue
        real = Poly(X**3 + a1 * X**2 + (b - 3 * p) * X + c - 2 * p * a1, X)
        intervals = real.intervals(eps=Rational(1, 10000))
        degree = sum(m for _, m in intervals)
        if degree != 3:
            continue
        inside = []
        for (lo, hi), _ in intervals:
            if 0 <= lo:
                near, far = lo, hi
            elif hi <= 0:
                near, far = -hi, -lo
            else:
                near, far = 0, max(-lo, hi)
            assert far**2 <= 4 * p or near**2 > 4 * p
            inside.append(far**2 <= 4 * p)
        if all(inside):
            candidates.append((a1, b, c))

    assert candidates == [(1, -43, -1224)]
    _, b, c = candidates[0]
    assert constant + (p + 1) * b + c == 2057786
    print(f"F127 Hasse–Witt matrix {hw.tolist()}, residues (1, 84, 46), lifts {candidates}")


def quartic_pencils():
    for p, a in [(7, 0), (11, 0), (7, 1), (11, 1), (101, 1), (503, 1)]:
        f = X**4 + X
        disc = Poly(-4 * a**3 - 27 * f**2, X, modulus=p)
        if a:
            assert disc.gcd(disc.diff()).degree() == 0
        else:
            assert Poly(f, X, modulus=p).gcd(Poly(f.diff(X), X, modulus=p)).degree() == 0
        branch2 = 0
        branch3 = 1
        nc, nd = 1, 1 + character(-27, p)
        split = 0
        for x in range(p):
            value = (x**4 + x) % p
            roots = [y for y in range(p) if (y**3 + a * y + value) % p == 0]
            count = len(roots)
            nc += count
            chi = character(-4 * a**3 - 27 * value**2, p)
            nd += 1 + chi if a or value else 1 + character(-27, p)
            if chi == 0:
                assert count in (1, 2)
                branch2 += count == 2
                branch3 += count == 1
            else:
                assert (2 * count + chi - 1) == 6 * (count == 3)
                split += count == 3
        # A squarefree discriminant has no finite triple fibres. In the cyclic
        # case the two sheets split simultaneously at every rational value.
        branch3_split = branch3 * (character(-27, p) == 1)
        assert 6 * split == 2 * nc + nd - 2 * (p + 1) - 3 * branch2 - 2 * branch3_split
        print(f"F{p}, a={a}, C={nc}, discriminant cover={nd}, split={split}")


def modular_rank(rows, modulus):
    basis = {}
    for row in rows:
        row = [c % modulus for c in row]
        for pivot in range(len(row)):
            if row[pivot] == 0:
                continue
            if pivot not in basis:
                inverse = pow(row[pivot], -1, modulus)
                basis[pivot] = [c * inverse % modulus for c in row]
                break
            row = [(a - row[pivot] * b) % modulus for a, b in zip(row, basis[pivot])]
    return len(basis)


def check_pencil_rank(left, right):
    rows = left + right
    columns = defaultdict(list)
    for i, row in enumerate(rows):
        for point in row:
            columns[point].append(i)
    adjacent = [set() for _ in rows]
    private = set()
    for incidences in columns.values():
        if len(incidences) == 1:
            private.add(incidences[0])
        else:
            a, b = incidences
            assert a < len(left) <= b
            adjacent[a].add(b)
            adjacent[b].add(a)
    unseen = set(range(len(rows)))
    closed = []
    while unseen:
        frontier = {next(iter(unseen))}
        component = set()
        while frontier:
            component.update(frontier)
            frontier = set.union(*(adjacent[i] for i in frontier)) - component
        unseen.difference_update(component)
        if not component & private:
            closed.append(sum(i < len(left) for i in component))
    matrix = [[int(point in row) for point in columns] for row in rows]
    differences = []
    for start, stop in [(0, len(left)), (len(left), len(rows))]:
        for row in matrix[start + 1:stop]:
            differences.append([a - b for a, b in zip(row, matrix[start])])
    for modulus in (2, 3, 5, 101):
        assert modular_rank(matrix, modulus) == len(rows) - len(closed)
        correction = any(size % modulus for size in closed)
        assert modular_rank(differences, modulus) == len(rows) - 2 - len(closed) + correction


def pencil_rank_fixtures():
    # A closed component with three rows on either side tests characteristic 3.
    grid_left = [{(i, j) for j in range(3)} for i in range(3)]
    grid_right = [{(i, j) for i in range(3)} for j in range(3)]
    check_pencil_rank(grid_left, grid_right)
    p = 101
    points = [(0, 1, 0)] + [
        (x, y, 1) for x in range(p) for y in range(p)
        if (y**3 + y + x**4 + x) % p == 0
    ]

    def line(p1, p2):
        cross = [(p1[(i + 1) % 3] * p2[(i + 2) % 3]
                  - p1[(i + 2) % 3] * p2[(i + 1) % 3]) % p for i in range(3)]
        inverse = pow(next(c for c in cross if c), -1, p)
        return tuple(c * inverse % p for c in cross)

    tested = 0
    for a, b in combinations(points[:10], 2):
        sides = []
        for anchor in (a, b):
            fibres = defaultdict(set)
            common = line(a, b)
            for point in points:
                if point != anchor:
                    key = line(anchor, point)
                    if key != common:
                        fibres[key].add(point)
            sides.append([fibre for fibre in fibres.values() if len(fibre) == 3])
        if all(sides):
            check_pencil_rank(*sides)
            tested += 1
    assert tested == 45
    print("Quartic two-pencil rank reproduced on 45 anchor pairs and one closed grid")


def genus_four_ambiguity():
    for p in (7, 11, 127, 503, 1009):
        first = Poly(1 + T**4 + p**4 * T**8, T)
        second = first + Poly(p * T**3 - p * (p + 1) * T**4 + p**2 * T**5, T)
        assert all(c % p == 0 for c in (first - second).all_coeffs())
        assert first.eval(1) == second.eval(1) == p**4 + 2
        assert first.eval(-1) - second.eval(-1) == 2 * p * (p + 1)
        for real in (X**4 - 4 * p * X**2 + 2 * p**2 + 1,
                     X**4 - 4 * p * X**2 + p * X + p**2 - p + 1):
            points = [multiple * sqrt(p) for multiple in (-2, -1, 0, 1, 2)]
            for sign, point in zip((1, -1, 1, -1, 1), points):
                assert sign * real.subs(X, point) > 0
        print(f"F{p}, genus-4 collision at L(1)={first.eval(1)}, separated at L(-1)")


if __name__ == "__main__":
    prime_field_trace_fixture()
    quartic_pencils()
    pencil_rank_fixtures()
    genus_four_ambiguity()
