"""Exact rational-place rank certificates on fixed synthetic curve families."""
from collections import Counter, defaultdict
from itertools import combinations, product
from random import Random

from sympy import Poly, factorint, symbols

from verify_closed_places import QuadraticField, projective_lines, rational_line_sections


class Extension:
    def __init__(self, p, degree):
        self.p = p
        self.degree = degree
        self.elements = list(product(range(p), repeat=degree))
        self.one = (1,) + (0,)*(degree-1)
        if degree == 1:
            self.reduction = (0,)
        elif degree in (2, 4):
            if degree == 4:
                assert p % 4 == 1
            nonresidue = next(n for n in range(2, p) if pow(n, (p-1)//2, p) == p-1)
            self.reduction = (nonresidue,) + (0,)*(degree-1)
        else:
            a, b = next((a, b) for a, b in product(range(p), repeat=2)
                        if all((t**3-a*t-b) % p for t in range(p)))
            self.reduction = (b, a, 0)

    def mul(self, left, right):
        coefficients = [0]*(2*self.degree-1)
        for i, a in enumerate(left):
            for j, b in enumerate(right):
                coefficients[i+j] += a*b
        for degree in range(len(coefficients)-1, self.degree-1, -1):
            for i, c in enumerate(self.reduction):
                coefficients[degree-self.degree+i] += c*coefficients[degree]
        return tuple(c % self.p for c in coefficients[:self.degree])

    def power(self, value, exponent):
        result = self.one
        while exponent:
            if exponent & 1:
                result = self.mul(result, value)
            exponent //= 2
            if exponent:
                value = self.mul(value, value)
        return result

    def add(self, left, right):
        return tuple((a+b) % self.p for a, b in zip(left, right))


def count_quartics(p, shifts):
    counts = {b: [] for b in shifts}
    for d in (1, 2, 3):
        field = Extension(p, d)
        counts_y = Counter(field.add(field.power(y, 3), y) for y in field.elements)
        x_values = Counter(field.add(field.power(x, 4), x) for x in field.elements)
        for shift in shifts:
            total = 1
            for values, multiplicity in x_values.items():
                a, *rest = values
                key = ((-a-shift) % p, *((-c) % p for c in rest))
                total += multiplicity*counts_y[key]
            counts[shift].append(total)
    return counts


def count_hyperelliptic(p, genera, linear_coefficients, shifts):
    counts = {(g, a, b): [] for g, a, b in product(genera, linear_coefficients, shifts)}
    for d in range(1, max(genera)+1):
        field = Extension(p, d)
        roots = Counter(field.mul(y, y) for y in field.elements)
        for g in (g for g in genera if g >= d):
            powers = [field.power(x, 2*g+1) for x in field.elements]
            for linear in linear_coefficients:
                x_values = Counter(field.add(x_power, tuple(linear*c % p for c in x))
                                   for x, x_power in zip(field.elements, powers))
                for shift in shifts:
                    total = 1
                    for values, multiplicity in x_values.items():
                        first, *rest = values
                        total += multiplicity*roots[((first+shift) % p, *rest)]
                    counts[g, linear, shift].append(total)
    return counts


def jacobian_order(p, counts):
    g = len(counts)
    traces = [p**i+1-n for i, n in enumerate(counts, 1)]
    coefficients = [1]
    for i in range(1, g+1):
        coefficient, remainder = divmod(-sum(coefficients[i-j]*traces[j-1]
                                              for j in range(1, i+1)), i)
        assert remainder == 0
        coefficients.append(coefficient)
    return sum(coefficients) + sum(coefficients[i]*p**(g-i) for i in range(g))


def eligible_prime(order, n):
    return max((int(ell) for ell, valuation in factorint(order).items()
                if ell > 2 and valuation == 1 and order//ell < n), default=None)


class Rank:
    def __init__(self, modulus):
        self.modulus = modulus
        self.basis = {}

    def add(self, vector):
        p = self.modulus
        residual = [c % p for c in vector]
        for pivot in range(len(vector)):
            scale = residual[pivot]
            if not scale:
                continue
            if pivot not in self.basis:
                inverse = pow(scale, -1, p)
                self.basis[pivot] = [c*inverse % p for c in residual]
                return
            row = self.basis[pivot]
            residual[pivot:] = [(a-scale*b) % p
                                for a, b in zip(residual[pivot:], row[pivot:])]

    def __len__(self):
        return len(self.basis)


def normal(values, p):
    inverse = pow(next(c for c in values if c), -1, p)
    return tuple(c*inverse % p for c in values)


def cross(left, right, p):
    return tuple((left[(i+1)%3]*right[(i+2)%3]-left[(i+2)%3]*right[(i+1)%3]) % p
                 for i in range(3))


def quartic_rational_points(p, shift):
    ys = defaultdict(list)
    for y in range(p):
        ys[(y**3+y) % p].append(y)
    return [(0, 1, 0)] + [(x, y, 1) for x in range(p)
                           for y in ys[(-x**4-x-shift) % p]]


def line_sections(points, p, shift, anchor=None):
    t = symbols("t")
    incidence = defaultdict(set)
    pairs = (combinations(range(len(points)), 2) if anchor is None else
             ((anchor, j) for j in range(len(points)) if j != anchor))
    for i, j in pairs:
        incidence[normal(cross(points[i], points[j], p), p)].update((i, j))
    tangents = []
    for i, (a, b, c) in enumerate(points):
        gradient = ((4*a**3+c**3) % p, (3*b*b*c+c**3) % p,
                    (3*a*c*c+b**3+3*b*c*c+4*shift*c**3) % p)
        tangent = normal(gradient, p)
        tangents.append(tangent)
        if anchor is None or i == anchor:
            incidence[tangent].add(i)

    for line, support in sorted(incidence.items()):
        intersection = {i: 1 for i in support}
        for i in support:
            if line != tangents[i]:
                continue
            P = points[i]
            for unit in ((1,0,0), (0,1,0), (0,0,1)):
                V = cross(line, unit, p)
                if any(cross(P, V, p)):
                    break
            X, Y, Z = (a+b*t for a, b in zip(P,V))
            restriction = Poly(X**4+X*Z**3+Y**3*Z+Y*Z**3+shift*Z**4, t, modulus=p)
            assert not restriction.is_zero
            intersection[i] = min(exponent for (exponent,), _ in restriction.terms())
        if sum(intersection.values()) == 4:
            yield line, intersection


def differences(sections, n, ell):
    basis = Rank(ell)
    if not sections:
        return 0
    reference = [sections[0].get(i,0) for i in range(n)]
    for section in sections[1:]:
        basis.add([section.get(i,0)-c for i,c in enumerate(reference)])
    return len(basis)


def anchor_prefix(points, p, shift, ell, seed):
    n = len(points)
    anchors = list(range(n))
    Random(seed).shuffle(anchors)
    seen = set()
    basis = Rank(ell)
    reference = None
    for step, i in enumerate(anchors, 1):
        for line, section in line_sections(points,p,shift,anchor=i):
            if line in seen:
                continue
            seen.add(line)
            row = [section.get(a,0) for a in range(n)]
            if reference is None:
                reference = row
            else:
                basis.add([a-b for a,b in zip(row,reference)])
            if len(basis) == n-2:
                return step, len(seen)
    return None


def quartic_panel():
    x = symbols("x")
    results = []
    smooth = 0
    for p in (7, 13, 19, 31, 37, 43, 61):
        shifts = (0, 1, 3)
        counts = count_quartics(p, shifts)
        if p == 13:
            assert counts[0] == [19,179,2182]
        if p == 7:
            assert counts[3] == [9,69,315]
        for shift in shifts:
            discriminant = Poly(-4-27*(x**4+x+shift)**2, x, modulus=p)
            if discriminant.gcd(discriminant.diff()).degree():
                continue
            smooth += 1
            points = quartic_rational_points(p,shift)
            n = len(points)
            assert n == counts[shift][0]
            order = jacobian_order(p, counts[shift])
            ell = eligible_prime(order,n)
            sections = [section for _, section in line_sections(points,p,shift)]
            if p in (7, 13):
                direct = list(rational_line_sections(QuadraticField(p), projective_lines(p), shift))
                named = [Counter({points[i]: m for i,m in row.items()}) for row in sections]
                canonical = lambda rows: sorted(tuple(sorted(row.items())) for row in rows)
                assert canonical(direct) == canonical(named)
            if ell is None:
                continue
            split = [section for section in sections if len(section)==4]
            r0 = differences(split,n,ell)
            r1 = differences(sections,n,ell)
            assert r0 <= r1 <= n-2
            pattern = anchor_prefix(points,p,shift,ell,p*1000+shift)
            assert (pattern is not None) == (r1 == n-2)
            results.append((p, shift, n, order, ell, len(split), len(sections), r0, r1, pattern))
    return smooth, results


def interpolate(points, p):
    coefficients = [0]*len(points)
    for a,b in points:
        polynomial = [1]
        denominator = 1
        for c,_ in points:
            if c == a:
                continue
            trial = [0]*(len(polynomial)+1)
            for i,d in enumerate(polynomial):
                trial[i] -= c*d
                trial[i+1] += d
            polynomial = [c % p for c in trial]
            denominator = denominator*(a-c) % p
        scale = b*pow(denominator,-1,p) % p
        coefficients = [(a+scale*b) % p for a,b in zip(coefficients,polynomial)]
    return coefficients


def divide_linear(coeffs,a,p):
    quotient = [0]*(len(coeffs)-1)
    for i in range(len(quotient)-1,-1,-1):
        quotient[i] = (coeffs[i+1] + (a*quotient[i+1] if i+1 < len(quotient) else 0)) % p
    return quotient, (coeffs[0]+a*quotient[0]) % p


def hyperelliptic_rows(p, g, linear, shift, f_values, supported, higher_pole=False):
    anchor_count = g+2 if higher_pole else g+1
    norm_degree = 2*g+2 if higher_pole else 2*g+1
    reps = {a: y for a,y in supported}
    abscissae = list(reps)
    for chosen in combinations(supported,anchor_count):
        for signs in product((1,-1),repeat=anchor_count-1):
            anchors = [chosen[0]]+[(a,sign*b) for sign,(a,b) in zip(signs,chosen[1:])]
            h = interpolate(anchors,p)
            if higher_pole and not h[-1]:
                continue
            norm = [0]*(norm_degree+1)
            norm[0], norm[1], norm[2*g+1] = shift, linear, 1
            for i,a in enumerate(h):
                for j,b in enumerate(h):
                    norm[i+j] = (norm[i+j]-a*b) % p
            incidence = {}
            for a in range(p):
                y = sum(c*pow(a,i,p) for i,c in enumerate(h)) % p
                if (y*y-f_values[a]) % p:
                    continue
                count = 0
                while len(norm)>1:
                    quotient, remainder = divide_linear(norm,a,p)
                    if remainder:
                        break
                    norm = quotient
                    count += 1
                if y:
                    incidence[a] = count if y == reps[a] else -count
            if len(norm)==1:
                yield [incidence.get(a,0) for a in abscissae]


def hyperelliptic_panel():
    x = symbols("x")
    results = []
    smooth = 0
    for p in (5, 13, 17):
        genera, linear_coefficients, shifts = (2,3,4), (1,2,3), (0,1,2,3,4)
        counts = count_hyperelliptic(p,genera,linear_coefficients,shifts)
        squares = {y*y % p:y for y in range((p-1)//2,0,-1)}
        for g,linear,shift in product(genera,linear_coefficients,shifts):
            f = Poly(x**(2*g+1)+linear*x+shift, x, modulus=p)
            if f.gcd(f.diff()).degree():
                continue
            smooth += 1
            f_values = [(a**(2*g+1)+linear*a+shift) % p for a in range(p)]
            support = [(a,squares[v]) for a,v in enumerate(f_values) if v in squares]
            n = 1+2*len(support)+f_values.count(0)
            assert n == counts[g,linear,shift][0]
            order = jacobian_order(p, counts[g,linear,shift])
            ell = eligible_prime(order,n)
            if ell is None:
                continue
            rank = Rank(ell)
            rows = 0
            for row in hyperelliptic_rows(p,g,linear,shift,f_values,support):
                rank.add(row)
                rows += 1
            rank_before = len(rank)
            extra = 0
            if rank_before < len(support)-1:
                for row in hyperelliptic_rows(p,g,linear,shift,f_values,support,higher_pole=True):
                    rank.add(row)
                    extra += 1
            assert rank_before <= len(rank) <= len(support)-1
            results.append((p, g, linear, shift, n, order, ell, len(support),
                            rows, rank_before, extra, len(rank)))
    return smooth, results


if __name__ == "__main__":
    smooth, quartics = quartic_panel()
    print(f"Quartics: {len(quartics)} qualified of {smooth} smooth models")
    for row in quartics:
        print("Quartic", *row)
    smooth, hyperelliptics = hyperelliptic_panel()
    print(f"Hyperelliptics: {len(hyperelliptics)} qualified of {smooth} smooth models")
    for row in hyperelliptics:
        print("Hyperelliptic", *row)
