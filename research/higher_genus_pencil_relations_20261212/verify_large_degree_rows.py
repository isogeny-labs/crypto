"""Synthetic checks of high-degree pencil rows and their Jacobian reduction."""
from collections import defaultdict
from itertools import combinations, product

from sympy import Poly, symbols

from verify_closed_places import QuadraticField
from verify_pencil_pairs import has_single_common_pole, mumford_support, quartic_pencils


def compose_disjoint(f, first, second, genus):
    """Compose coprime Mumford supports and reduce on an odd model."""
    u, v = first
    w, z = second
    assert u.gcd(w).degree() == 0
    correction = ((z-v) * u.invert(w)).rem(w)
    denominator = u*w
    numerator = (v + u*correction).rem(denominator)
    assert (f-numerator**2).rem(denominator).is_zero
    while denominator.degree() > genus:
        denominator = (f-numerator**2).exquo(denominator).monic()
        numerator = (-numerator).rem(denominator)
    return denominator, numerator


def support_polynomials(points, p, x):
    xs = [a for a, _ in points]
    assert len(set(xs)) == len(xs)
    return mumford_support(xs, {a: [b] for a, b in points}, p, x)


def direct_rows(f, support, degree, p):
    u, v = support
    rows = {}
    for t in range(p):
        h = v + t*u
        remainder = (f-h**2).exquo(u).monic()
        parts = remainder.factor_list()[1]
        if any(e != 1 for _, e in parts) or remainder.gcd(u*f).degree():
            continue
        chosen = [factor for factor, _ in parts if factor.degree() == degree]
        if len(chosen) != 1 or any(factor.degree() not in (1, degree) for factor, _ in parts):
            continue
        place = chosen[0]
        numerator = h.rem(place)
        points = tuple(sorted((int(-factor.nth(0)) % p, int(h.eval(-factor.nth(0))) % p)
                              for factor, _ in parts if factor.degree() == 1))
        label = tuple(int(c) % p for c in place.all_coeffs()), tuple(
            int(numerator.nth(i)) % p for i in range(degree))
        rows[label] = (points, t, place, numerator)
    return rows


def recover_rows(f, first, second, degree, genus, p):
    second_u, second_v = second
    reduced, ordinate = compose_disjoint(f, first, (second_u, -second_v), genus)
    r = genus+1-degree
    if reduced.degree() != 2*r:
        return set()
    # The test domain retains disjoint rational abscissae for the two tails.
    pieces = reduced.factor_list()[1]
    if any(poly.degree() != 1 or exponent != 1 for poly, exponent in pieces):
        return set()
    points = []
    for poly, _ in pieces:
        a = int(-poly.nth(0)) % p
        points.append((a, int(ordinate.eval(a)) % p))

    answers = set()
    x, = reduced.gens
    for indices in combinations(range(len(points)), r):
        second_tail = tuple(sorted(points[i] for i in indices))
        first_tail = tuple(sorted((a, -b % p) for i, (a, b) in enumerate(points)
                                  if i not in indices))
        parameters = []
        residues = []
        for (u, v), tail in zip((first, second), (first_tail, second_tail)):
            if any(int(u.eval(a)) % p == 0 or b == 0 for a, b in tail):
                break
            a, b = tail[0]
            t = (b-int(v.eval(a))) * pow(int(u.eval(a)) % p, -1, p) % p
            h = v + t*u
            if any(int(h.eval(a)-b) % p for a, b in tail):
                break
            tail_u = Poly(1, x, modulus=p)
            for a, _ in tail:
                tail_u *= Poly(x-a, x, modulus=p)
            residual = (f-h**2).exquo(u*tail_u).monic()
            if residual.degree() != degree or not residual.is_irreducible:
                break
            if residual.gcd(u*f).degree():
                break
            residues.append((residual, h.rem(residual)))
            parameters.append(t)
        if len(residues) == 2 and residues[0] == residues[1]:
            answers.add((first_tail, second_tail, *parameters))
    return answers


def verify_case(genus, degree):
    x = symbols("x")
    r = genus+1-degree
    for p in (11, 13, 17, 19, 23, 29):
        field = QuadraticField(p)
        f = Poly(x**(2*genus+1)+x+1, x, modulus=p)
        if f.gcd(f.diff()).degree():
            continue
        points = {}
        for a in range(p):
            choices = [b for b in field.roots[int(f.eval(a)) % p] if 0 < b < p]
            if choices:
                points[a] = choices
        if len(points) < genus + 2*r:
            continue
        abscissae = list(points)
        for offset in range(len(points)-genus+1):
            chosen = abscissae[offset:offset+genus]
            first = mumford_support(chosen, points, p, x)
            first_rows = direct_rows(f, first, degree, p)
            for first_tail, _, place, place_y in first_rows.values():
                available = [a for a in abscissae if a not in chosen
                             and a not in {x1 for x1, _ in first_tail}]
                for candidate in combinations(available, r):
                    second_tail = tuple((a, points[a][0]) for a in candidate)
                    tail_support = support_polynomials(second_tail, p, x)
                    second_u, second_y = compose_disjoint(
                        f, (place, place_y), tail_support, genus)
                    second = second_u, -second_y
                    if (second_u.degree() != genus or second_u.gcd(f*first[0]).degree()
                            or any(int(second_u.eval(a)) % p == 0 for a in candidate)):
                        continue
                    delta, _ = compose_disjoint(f, first, (second[0], -second[1]), genus)
                    if delta.degree() != 2*r or delta.gcd(delta.diff()).degree():
                        continue
                    second_rows = direct_rows(f, second, degree, p)
                    expected = set()
                    for label in first_rows.keys() & second_rows.keys():
                        first_places, t, _, _ = first_rows[label]
                        second_places, s, _, _ = second_rows[label]
                        if len({a for a, _ in first_places + second_places}) == 2*r:
                            expected.add((first_places, second_places, t, s))
                    obtained = recover_rows(f, first, second, degree, genus, p)
                    if expected:
                        assert obtained == expected
                        print(f"Genus {genus}, degree {degree}, F{p}: {len(expected)} "
                              f"collision rows agree with reduction and {len(expected)} recovered")
                        return
    raise AssertionError(f"No fixture in genus {genus} with degree {degree}")


def quartic_degree_three():
    p = 7
    zero = (0, 0, 0)
    assert all(x**3 % p != 2 for x in range(p))
    elements = list(product(range(p), repeat=3))

    def mul(a, b):
        a0, a1, a2 = a
        b0, b1, b2 = b
        return ((a0*b0+2*(a1*b2+a2*b1)) % p,
                (a0*b1+a1*b0+2*a2*b2) % p,
                (a0*b2+a1*b1+a2*b0) % p)

    def evaluate(terms, coefficients):
        return tuple(sum(a*b for a, b in zip(coordinates, coefficients)) % p
                     for coordinates in zip(*terms))

    def frobenius(a):
        a3 = mul(mul(a, a), a)
        return mul(a, mul(a3, a3))

    roots = defaultdict(list)
    for y in elements:
        roots[evaluate((mul(mul(y, y), y), y), (1, 1))].append(y)
    monomials = []
    for x in elements:
        x2 = mul(x, x)
        rhs = evaluate((mul(x2, x2), x, (3, 0, 0)), (-1, -1, -1))
        for y in roots[rhs]:
            if x[1:] == y[1:] == (0, 0):
                continue
            x_bar, y_bar = frobenius(x), frobenius(y)
            if (x, y) > min((x_bar, y_bar), (frobenius(x_bar), frobenius(y_bar))):
                continue
            monomials.append((x2, mul(x, y), x, mul(y, y), y, (1, 0, 0)))
    assert len(monomials) == (315 - 9) // 3

    pencils = []
    for poles, _, (first, second) in quartic_pencils():
        hits = set()
        for place, terms in enumerate(monomials):
            values = (evaluate(terms, first), evaluate(terms, second))
            assert values != (zero, zero)
            if values[1] == zero or any(evaluate(values, (1, t)) == zero for t in range(p)):
                hits.add(place)
        pencils.append((poles, hits))
    eligible = matched = 0
    for (left, left_hits), (right, right_hits) in combinations(pencils, 2):
        if has_single_common_pole(left, right):
            eligible += 1
            count = len(left_hits & right_hits)
            assert count <= 1
            matched += count
    assert eligible == 49466 and matched
    print(f"F7 quartic: {eligible} eligible pairs, {matched} cubic matches and maximum one per pair")


if __name__ == "__main__":
    for genus, degree in ((2, 2), (3, 3), (4, 3), (4, 4)):
        verify_case(genus, degree)
    quartic_degree_three()
