"""Synthetic checks for shared degree-two places in two composite conic pencils."""
from collections import defaultdict

from sympy import Poly, symbols

from verify_closed_places import QuadraticField, conic_values, rref


def count_cover(p):
    squares = defaultdict(list)
    fourth_powers = defaultdict(list)
    for y in range(p):
        squares[y*y % p].append(y)
        fourth_powers[pow(y, 4, p)].append(y)
    elliptic = [(x, w) for x in range(p) for w in squares[(x**4+x+1) % p]]
    genus_one_count = len(elliptic)+2
    quartic_count = sum(len(fourth_powers[(x**4+x+1) % p]) for x in range(p))
    quartic_count += len(fourth_powers[1])
    branch_count = sum(w == 0 for _, w in elliptic)
    nonsplit_affine = {(x, w) for x, w in elliptic if not squares[w]}
    inert = len(nonsplit_affine) + int(not squares[p-1])
    assert 2*inert == 2*genus_one_count-quartic_count-branch_count
    return elliptic, nonsplit_affine, inert, genus_one_count, quartic_count


def count_hyperelliptic_cover(p, elliptic):
    squares = defaultdict(list)
    for y in range(p):
        squares[y*y % p].append(y)
    count = 2 + sum(len(squares[(x**8+x*x+1) % p]) for x in range(p))
    inert = sum(not squares[x] for x, _ in elliptic)
    branch = sum(x == 0 for x, _ in elliptic) + 2
    assert 2*inert == 2*(len(elliptic)+2)-count-branch
    return count, inert


def quartic_points(k):
    fourth_roots = defaultdict(list)
    for y, square in enumerate(k.squares):
        fourth_roots[k.squares[square]].append(y)
    points = [(1, y, 0) for y in fourth_roots[1]]
    points.extend((x, y, 1) for x, x2 in enumerate(k.squares)
                  for y in fourth_roots[k.add(k.add(k.squares[x2], x), 1)])
    return points


def build_pencil(k, sign, inert_points, monomials):
    """Fix the preimage of a split fibre of the opposite elliptic pencil."""
    fibres = defaultdict(list)
    for x, w in sorted(inert_points):
        fibres[(w+sign*x*x) % k.p].append((x, w))
    base_parameter, points = next((t, pts) for t, pts in sorted(fibres.items()) if len(pts) == 2)
    assert base_parameter != 0
    anchor_points = {(x, y, 1) for x, w in points for y in k.roots[w]}
    assert len(anchor_points) == 4 and all(y >= k.p for _, y, _ in anchor_points)
    assert len({x for x, _, _ in anchor_points}) == 2
    constraints = []
    for point in sorted(anchor_points):
        terms = monomials[point]
        constraints.extend(([c % k.p for c in terms], [c // k.p for c in terms]))
    assert len(rref(constraints, k.p, 6)[1]) == 4

    denominator = (sign % k.p, 0, 0, 1, 0, -base_parameter % k.p)
    numerator = (sign*base_parameter % k.p, 0, 1, -base_parameter % k.p, 0, 1)
    assert all(sum(a*b for a, b in zip(row, conic)) % k.p == 0
               for row in constraints for conic in (numerator, denominator))
    assert [point for point, terms in monomials.items()
            if k.dot(denominator, terms) == k.dot(numerator, terms) == 0] == [
                point for point in monomials if point in anchor_points
            ]
    return numerator, denominator, anchor_points


def verify_conic_pair(p, nonsplit_affine, inert_count):
    k = QuadraticField(p)
    monomials = {point: conic_values(point, k) for point in quartic_points(k)}
    pencils = [build_pencil(k, sign, nonsplit_affine, monomials) for sign in (-1, 1)]
    excluded = pencils[0][2] | pencils[1][2]
    active_orbits = set()
    members_checked = 0
    names = sorted({min(point, tuple(k.conjugate[v] for v in point)) for point in monomials})
    higher_degree = [i for i, name in enumerate(names) if any(v >= p for v in name)]
    rows = []
    for sign, (numerator, denominator, base) in zip((-1, 1), pencils):
        sections = defaultdict(set)
        for point, terms in monomials.items():
            if point in base:
                continue
            a, b = k.dot(numerator, terms), k.dot(denominator, terms)
            assert a or b
            parameter = k.mul[a][k.inv(b)] if b else None
            x, y, z = point
            if z:
                assert parameter == k.add(k.squares[y], k.neg[k.mul[sign % p][k.squares[x]]])
            else:
                assert parameter == (0 if k.squares[y] == sign % p else None)
            if parameter is None or parameter < p:
                sections[parameter].add(point)
        reference = None
        for section in sections.values():
            if len(section) != 4:
                continue
            assert all((x, k.neg[y], z) in section for x, y, z in section)
            members_checked += 1
            vector = [int(name in section) for name in names]
            if reference is None:
                reference = vector
            else:
                rows.append([a-b for a, b in zip(vector, reference)])

    for point, terms in monomials.items():
        if point in excluded or all(coordinate < p for coordinate in point):
            continue
        x, y, _ = point
        actual = True
        for num, den, _ in pencils:
            a, b = k.dot(num, terms), k.dot(den, terms)
            actual &= b == 0 or k.mul[a][k.inv(b)] < p
        predicted = x < p and k.squares[y] < p
        assert actual == predicted
        if actual:
            active_orbits.add(min(point, tuple(k.conjugate[v] for v in point)))
    assert len(active_orbits) == inert_count-len(excluded)//2
    assert members_checked > 0
    name_index = {name: i for i, name in enumerate(names)}
    deck_partner = []
    for x, y, z in names:
        partner = (x, k.neg[y], z)
        conjugate = tuple(k.conjugate[value] for value in partner)
        deck_partner.append(name_index[min(partner, conjugate)])
    assert all(row[i] == row[j] for row in rows for i, j in enumerate(deck_partner))
    rank = len(rref(rows, 101, len(names))[1])
    rank_nonrational = len(rref([[row[i] for i in higher_degree] for row in rows],
                               101, len(higher_degree))[1])
    print(f"F{p}: {len(active_orbits)} shared orbits away from fixed support, "
          f"{members_checked} invariant full sections, formal closed rank "
          f"{rank-rank_nonrational} before the Prym projection")


if __name__ == "__main__":
    x = symbols("x")
    for p in (7, 11, 13, 17, 19, 23, 29, 47, 101, 251):
        f = Poly(x**4+x+1, x, modulus=p)
        assert f.gcd(f.diff()).degree() == 0
        elliptic, affine, inert, n1, n3 = count_cover(p)
        hyper_count, hyper_inert = count_hyperelliptic_cover(p, elliptic)
        print(f"F{p}: quotient points {n1}, quartic points {n3}, nonsplit fibres {inert}")
        print(f"  hyperelliptic points {hyper_count}, nonsplit fibres {hyper_inert}")
        if p in (11, 17, 19):
            verify_conic_pair(p, affine, inert)
