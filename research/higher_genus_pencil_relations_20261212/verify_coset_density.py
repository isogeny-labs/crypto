"""Exact quadratic-character counts for split divisor classes on toy curves."""
from collections import Counter, defaultdict
from itertools import combinations
from math import comb, prod

from verify_relation_saturation import cross, normal


def legendre(value, p):
    assert value % p
    return 1 if pow(value % p, (p-1)//2, p) == 1 else -1


def elementary(weights, degree):
    powers = {j: sum(w**j for w in weights) for j in range(1, degree+1)}
    values = [1]
    for j in range(1, degree+1):
        numerator = sum((-1)**(i-1)*powers[i]*values[j-i] for i in range(1,j+1))
        quotient, remainder = divmod(numerator, j)
        assert remainder == 0
        values.append(quotient)
    return values[degree]


def hyperelliptic_cosets(p, g, a):
    assert (2*g*a) % p
    root_histogram = Counter(y*y % p for y in range(p))
    weighted_points = 1  # the Abel base point at infinity
    weights = []
    for x in range(p):
        n = root_histogram[(pow(x,2*g+1,p)+a*x) % p]
        if not n:
            continue
        chi = legendre(x if x else a, p)
        weighted_points += n*chi
        if n == 2:
            weights.append(2*chi)
    assert weighted_points**2 <= (2*g-2)**2*p
    direct = Counter()
    for group in combinations(weights, g):
        direct[prod(1 if w > 0 else -1 for w in group)] += 2**g
    mass = 2**g*comb(len(weights), g)
    bias = elementary(weights, g)
    assert direct[1]+direct[-1] == mass
    assert direct[1]-direct[-1] == bias
    return direct[1], direct[-1]


def quartic_cosets(p):
    assert p % 4 == 1 and p > 3
    fourth_roots = defaultdict(list)
    for y in range(p):
        fourth_roots[pow(y,4,p)].append(y)
    points = [(1,y,0) for y in fourth_roots[1]]
    points += [(x,y,1) for x in range(p)
               for y in fourth_roots[(x*(x-1)*(x-2)*(x-3)) % p]]
    characters = []
    tangents = []
    for x,y,z in points:
        if z == 0:
            characters.append(1)
        elif x == 0:
            characters.append(legendre(6,p))
        elif x == 1:
            characters.append(legendre(2,p))
        else:
            characters.append(legendre(x*(x-1),p))
        # Derivatives of Y^4 - X(X-Z)(X-2Z)(X-3Z).
        factors = [x-i*z for i in range(4)]
        dx = -sum(prod(factors[j] for j in range(4) if j != i) for i in range(4))
        dz = sum(i*prod(factors[j] for j in range(4) if j != i) for i in range(4))
        tangents.append(normal((dx % p, 4*y**3 % p, dz % p),p))
    assert sum(characters)**2 <= 16*p

    incidences = defaultdict(set)
    for i,j in combinations(range(len(points)),2):
        line = normal(cross(points[i],points[j],p),p)
        incidences[line].update((i,j))

    by_residual = Counter()
    for line, support in incidences.items():
        if len(support) == 4:
            for residual in support:
                by_residual[residual] += 1
                assert prod(characters[i] for i in support-{residual}) == characters[residual]
        elif len(support) == 3:
            residual, = [i for i in support if tangents[i] == line]
            by_residual[residual] += 1
            assert prod(characters[i] for i in support) == characters[residual]

    direct = Counter()
    for i,j,k in combinations(range(len(points)),3):
        normal_vector = cross(points[i],points[j],p)
        if sum(a*b for a,b in zip(normal_vector,points[k])) % p:
            direct[characters[i]*characters[j]*characters[k]] += 1
    mass = comb(len(points),3)-sum(by_residual.values())
    bias = elementary(characters,3)-sum(characters[i]*count for i,count in by_residual.items())
    assert direct[1]+direct[-1] == mass
    assert direct[1]-direct[-1] == bias
    return len(points), direct[1], direct[-1], sum(by_residual.values())


if __name__ == "__main__":
    for p in (7,13,17,19,29,37,43):
        for g in (2,3,4):
            plus, minus = hyperelliptic_cosets(p,g,1)
            print(f"Hyperelliptic F{p} genus {g}: {plus} / {minus} split classes")
    for p in (5,13,17,29,37,41,53,61):
        n,plus,minus,bad = quartic_cosets(p)
        print(f"Quartic F{p} N={n}: {plus} / {minus} noncollinear triples, {bad} collinear excluded")
