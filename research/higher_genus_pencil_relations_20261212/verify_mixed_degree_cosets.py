"""Exact fixed-quadratic-place completion counts in toy character cosets."""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import combinations
from math import comb, prod

from verify_closed_places import QuadraticField
from verify_coset_density import legendre


def norm(k, x):
    return k.mul[x][k.conjugate[x]]


def quadratic_character(k, x):
    value = norm(k, x)
    assert 0 < value < k.p
    return legendre(value, k.p)


def hyperelliptic_counts(g, p):
    k = QuadraticField(p)
    f_coeff = [0, 1] + [0]*(2*g-1) + [1]
    raw_rational = [x for x in range(1, p)
                    if len([y for y in k.roots[k.eval(f_coeff,x)] if 0 < y < p]) == 2]
    quadratic = []
    for x in range(p, p*p):
        if x > k.conjugate[x]:
            continue
        root_set = k.roots[k.eval(f_coeff,x)]
        if len(root_set) == 2:
            chi = quadratic_character(k,x)
            quadratic.extend([(x,y,chi) for y in root_set])
    rational_patterns = Counter()
    for roots in combinations(raw_rational, g-2):
        sign = prod(legendre(x,p) for x in roots)
        rational_patterns[sign] += 2**(g-2)
    assert sum(rational_patterns.values()) == 2**(g-2)*comb(len(raw_rational),g-2)

    # Independently enumerate rational tails as actual signed points.
    signed_points = [(x,y) for x in raw_rational for y in k.roots[k.eval(f_coeff,x)] if y < p]
    tails = Counter()
    for places in combinations(signed_points,g-2):
        if len({x for x,_ in places}) == len(places):
            tails[prod(legendre(x,p) for x,_ in places)] += 1
    assert tails == rational_patterns
    cap = 2**(g-2)*comb(len(raw_rational),g-2)
    return quadratic, {sign: [tails[sign*char] for _,_,char in quadratic] for sign in (-1,1)}, cap


def quartic_completions(p, half_base=False):
    assert p % 4 == 1 and p > 3
    k = QuadraticField(p)
    fourth_roots = defaultdict(list)
    for y, square in enumerate(k.squares):
        fourth_roots[k.squares[square]].append(y)
    points = [(1,y,0) for y in fourth_roots[1]]
    for x in range(p*p):
        value = 1
        for i in range(4):
            value = k.mul[value][k.add(x,k.neg[i])]
        points.extend((x,y,1) for y in fourth_roots[value])
    rational = [P for P in points if all(z < p for z in P)]
    base = rational[:len(rational)//2] if half_base else rational
    higher = [(P,tuple(k.conjugate[z] for z in P)) for P in points
              if P < tuple(k.conjugate[z] for z in P)]

    def char(P):
        x, _, z = P
        if z == 0:
            return 1
        if x in (0,1):
            assert all(a < p for a in P)
            return legendre(6 if x == 0 else 2,p)
        return quadratic_character(k,k.mul[x][k.add(x,k.neg[1])]) if P not in rational else legendre(x*(x-1),p)

    rational_char = Counter(char(P) for P in base)
    totals = {sign: [] for sign in (-1,1)}
    for P,conjugate in higher:
        vector = tuple(k.add(k.mul[P[(i+1)%3]][conjugate[(i+2)%3]],
                             k.neg[k.mul[P[(i+2)%3]][conjugate[(i+1)%3]]])
                       for i in range(3))
        inverse = k.inv(next(v for v in vector if v))
        line = tuple(k.mul[v][inverse] for v in vector)
        assert all(c < p for c in line)
        off_line = [R for R in base if k.dot(line,R) != 0]
        assert len(base)-len(off_line) <= 2
        label = char(P)
        for sign in totals:
            forbidden = sum(char(R) == sign*label for R in base if k.dot(line,R) == 0)
            direct = sum(char(R)*label == sign for R in off_line)
            assert direct == rational_char[sign*label]-forbidden
            totals[sign].append(direct)
    return higher, totals, len(base)


def report(name, p, labels, totals, cap):
    for sign, counts in sorted(totals.items()):
        mass = sum(counts)
        assert all(0 <= count <= cap for count in counts)
        assert sum(c*c for c in counts) <= len(labels)*cap**2
        if mass == 0:
            print(f"{name} F{p}, sign {sign}: no representatives, {len(labels)} labels")
            continue
        represented = sum(c > 0 for c in counts)
        collision = Fraction(sum(c*c for c in counts), mass**2)
        assert collision >= Fraction(1,represented)
        print(f"{name} F{p}, sign {sign}: {represented}/{len(labels)} labels, "
              f"counts {min(counts)}–{max(counts)}, collision {collision}")


if __name__ == "__main__":
    for p in (7,13,17,29):
        for genus in (2,3,4):
            labels, totals, cap = hyperelliptic_counts(genus,p)
            report(f"Hyperelliptic genus {genus}",p,labels,totals,cap)
    for p in (5,13,17,29):
        labels, totals, cap = quartic_completions(p)
        report("Quartic",p,labels,totals,cap)
    labels, totals, cap = quartic_completions(29,half_base=True)
    report("Quartic with half the rational base",29,labels,totals,cap)
