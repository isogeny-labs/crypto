"""Finite checks of the shared-place bound for pairs of pencils."""
from itertools import combinations, product

from sympy import Poly, groebner, symbols

from verify_closed_places import QuadraticField, conic_values, null_basis, quartic_points


def mumford_support(abscissae, roots, p, x):
    u = Poly(1, x, modulus=p)
    for a in abscissae:
        u *= Poly(x-a, x, modulus=p)
    v = Poly(0, x, modulus=p)
    for a in abscissae:
        term = u.exquo(Poly(x-a, x, modulus=p))
        denominator = int(term.eval(a)) % p
        v += roots[a][0] * pow(denominator, -1, p) * term
    return u, v


def implicit_equation(f, u, v, other_u, other_v):
    """Find the unique equation of bidegree (g+1, g+1) by linear algebra."""
    p = f.get_modulus()
    n = u.degree() + 1
    zero, one = Poly(0, *f.gens, modulus=p), Poly(1, *f.gens, modulus=p)

    def multiply(left, right):
        a, b = left
        c, d = right
        return a*c + f*b*d, a*d + b*c

    def powers(denominator, numerator):
        series = [(one, zero)]
        for _ in range(n):
            series.append(multiply(series[-1], (-numerator, one)))
        return [(denominator**(n-i)*a, denominator**(n-i)*b)
                for i, (a, b) in enumerate(series)]

    exponents = list(product(range(n+1), repeat=2))
    terms = [multiply(a, b) for a, b in product(powers(u, v), powers(other_u, other_v))]
    constraints = []
    for parity in (0, 1):
        max_degree = max(term[parity].degree() for term in terms)
        for degree in range(max_degree+1):
            constraints.append([int(term[parity].nth(degree)) for term in terms])
    kernel = null_basis(constraints, p, len(terms))
    assert len(kernel) == 1
    t, s = symbols("t s")
    equation = Poly.from_dict(dict(zip(exponents, kernel[0])), (t, s), modulus=p)
    assert equation.degree(t) == equation.degree(s) == n
    return equation


def check_singular_locator(f, supports, source, q):
    u, v, other_u, other_v = supports
    equation = implicit_equation(f, *supports)
    t, s = equation.gens

    def value(poly, a, b):
        return sum(c*pow(a, i, q)*pow(b, j, q) for (i, j), c in poly.terms()) % q

    equations = [equation, equation.diff(t), equation.diff(s)]
    singular = {(a, b) for a, b in product(range(q), repeat=2)
                if not any(value(poly, a, b) for poly in equations)}
    assert set(source.values()) <= singular

    def rational_roots(polynomial):
        assert not polynomial.is_zero
        return {int(-factor.nth(0)) % q for factor, _ in polynomial.factor_list()[1]
                if factor.degree() == 1}

    basis = groebner([poly.as_expr() for poly in equations], t, s, modulus=q)
    eliminant = next(expr for expr in reversed(list(basis)) if not expr.has(t))
    eliminated = set()
    for b in rational_roots(Poly(eliminant, s, modulus=q)):
        fibre = Poly(0, t, modulus=q)
        for poly in equations:
            fibre = fibre.gcd(Poly(poly.as_expr().subs(s, b), t, modulus=q))
        eliminated.update((a, b) for a in rational_roots(fibre))
    assert eliminated == singular

    # Recover the relevant abscissae from the degree-g fibre constraint.
    located = set()
    for a, b in eliminated:
        y = v + a*u
        other_y = other_v + b*other_u
        common = (y-other_y).gcd(f-y**2)
        for factor, _ in common.factor_list()[1]:
            if factor.degree() == 2 and factor.gcd(u*other_u*f).degree() == 0:
                located.add((tuple(int(c) % q for c in factor.all_coeffs()), a, b))
    return located


def hyperelliptic_pairs():
    x = symbols("x")
    for g in (2, 3, 4):
        cases = overlapping = matched = signed = max_same = max_opposite = 0
        duplicate_max = 0
        locator_checks = set()
        for p in (13, 17, 19, 23, 29, 31, 37):
            k = QuadraticField(p)
            curve = Poly(x**(2*g+1)+x+1, x, modulus=p)
            if curve.gcd(curve.diff()).degree():
                continue
            coefficients = [int(curve.nth(i)) % p for i in range(curve.degree()+1)]
            split = {}
            for a in range(p):
                roots = [b for b in k.roots[k.eval(coefficients, a)] if 0 < b < p]
                if roots:
                    split[a] = roots
            if len(split) < 2*g:
                continue
            abscissae = list(split)
            windows = [tuple(abscissae[i:i+g]) for i in range(len(split)-g+1)]
            places = [(a, b) for a in range(p, p*p) if a < k.conjugate[a]
                      for b in k.roots[k.eval(coefficients, a)] if b]
            rows = []
            supports = []
            for window in windows:
                u, v = mumford_support(window, split, p, x)
                supports.append((u, v))
                assert (curve-v**2).rem(u).is_zero and u.gcd(curve).degree() == 0
                uc, vc = ([int(poly.nth(i)) % p for i in range(poly.degree()+1)]
                          for poly in (u, v))
                known = {}
                for a, b in places:
                    denominator = k.eval(uc, a)
                    assert denominator
                    slope = k.mul[k.add(b, k.neg[k.eval(vc, a)])][k.inv(denominator)]
                    if slope < p:
                        known[a, b] = slope
                rows.append(known)
                duplicate_max = max(duplicate_max, len(known))
            for i, j in combinations(range(len(windows)), 2):
                cases += 1
                shared_anchors = bool(set(windows[i]) & set(windows[j]))
                overlapping += shared_anchors
                common = rows[i].keys() & rows[j].keys()
                same = len(common)
                opposite = len(rows[i].keys() & {(a, k.neg[b]) for a, b in rows[j]})
                assert same <= g*(g-1) and opposite <= g*(g-1)
                matched += same
                signed += opposite
                max_same = max(max_same, same)
                max_opposite = max(max_opposite, opposite)
                if same and shared_anchors not in locator_checks:
                    direct = {}
                    expected = set()
                    for a, b in common:
                        parameter_pair = rows[i][a, b], rows[j][a, b]
                        direct[a, b] = parameter_pair
                        a_bar = k.conjugate[a]
                        trace = k.add(a, a_bar)
                        norm = k.mul[a][a_bar]
                        assert trace < p and norm < p
                        expected.add(((1, -trace % p, norm), *parameter_pair))
                    found = check_singular_locator(curve, supports[i]+supports[j], direct, p)
                    assert found == expected
                    locator_checks.add(shared_anchors)
        assert cases > overlapping > 0 and matched > 0 and signed > 0
        assert duplicate_max > g*(g-1)
        assert locator_checks == {False, True}
        print(f"Genus {g}: {cases} pairs ({overlapping} overlapping), {matched} same-sign and "
              f"{signed} opposite-sign hits, maxima {max_same}/{max_opposite}; "
              f"duplicate-control maximum {duplicate_max}; two exact singular locators")


def smooth_conic(conic, p):
    a, b, c, d, e, f = conic
    return (4*a*d*f+b*c*e-a*e**2-d*c**2-f*b**2) % p != 0


def quartic_pencils():
    p, shift = 7, 3
    k = QuadraticField(p)
    points = quartic_points(k, shift)
    rational = [point for point in points if all(value < p for value in point)]
    quadratic = sorted({tuple(sorted((point, tuple(k.conjugate[x] for x in point))))
                        for point in points if point not in rational})
    monomials = {point: conic_values(point, k) for point in points}
    pencils = []
    for pair in combinations(quadratic, 2):
        base = set(pair[0] + pair[1])
        constraints = []
        for place in pair:
            terms = monomials[place[0]]
            constraints.extend(([v % p for v in terms], [v // p for v in terms]))
        basis = null_basis(constraints, p, 6)
        if len(basis) != 2:
            continue
        members = [basis[1]] + [tuple((v + t*w) % p for v, w in zip(*basis))
                                for t in range(p)]
        supports = [{P for P, terms in monomials.items() if k.dot(member, terms) == 0}
                    for member in members]
        assert all(base <= support for support in supports)
        # A smooth pole conic and any other member have only the four
        # displayed base points in common, by Bézout.
        poles = {}
        for member, support in zip(members, supports):
            if smooth_conic(member, p) and len(support) == 8:
                residual = support - base
                for point in residual.intersection(rational):
                    assert point not in poles
                    poles[point] = residual
        if poles:
            hits = {place for support in supports for place in quadratic
                    if set(place) <= support - base}
            pencils.append((poles, hits, basis))
    return pencils


def has_single_common_pole(left, right):
    return any(left[point] & right[point] == {point} for point in left.keys() & right.keys())


def quartic_conic_pairs():
    pencils = quartic_pencils()
    eligible = matched = max_hits = 0
    for (left, left_hits, _), (right, right_hits, _) in combinations(pencils, 2):
        if not has_single_common_pole(left, right):
            continue
        # Each section has eight distinct points, so all four poles are
        # simple and there are no further poles outside F_(p^2).
        count = len(left_hits & right_hits)
        assert count <= 6
        eligible += 1
        matched += count
        max_hits = max(max_hits, count)
    assert eligible and matched
    print(f"F7 quartic: {eligible} conic pencil pairs with one common simple pole, "
          f"{matched} quadratic matches in total, maximum {max_hits}")


if __name__ == "__main__":
    hyperelliptic_pairs()
    quartic_conic_pairs()
