"""Check order-forty-eight pole cancellations by exact integer interpolation."""

from argparse import ArgumentParser
from functools import cache
from math import gcd, prod

from flint import fmpz_mod_poly_ctx, fmpz_poly
from sympy import nextprime

from doubled_thirty_six import B, QUARTIC, S, constant, divide, multiple, weight
from order_forty_eight import odd_abscissa, primitive_level


@cache
def level_abscissa(index):
    index = min(index % 48, -index % 48)
    assert index
    if index == 24:
        return constant(0)
    if index > 12:
        # Translation by the cyclic two-torsion point sends x to b/x.
        return divide(constant(B), multiple(24-index)[0])
    return multiple(index)[0]


def weighted_degree(polynomial):
    return max((2*s+a+2*b for (s, a, b), _ in polynomial.terms()), default=0)


def coefficients_in_a(polynomial):
    groups = {}
    for (s, a, b), coefficient in polynomial.terms():
        groups.setdefault((s, b), {})[a] = int(coefficient)
    packed = [dict() for _ in range(max((s for s, _ in groups), default=0)+1)]
    for (s, b), terms in groups.items():
        packed[s][b] = fmpz_poly([terms.get(a, 0) for a in range(max(terms)+1)])
    return packed


def specialize(packed, a_value, polynomial):
    return [polynomial([terms[b](a_value) if b in terms else 0
                        for b in range(max(terms, default=0)+1)]) for terms in packed]


def pole_data(kind, residue):
    center = level_abscissa(2*residue+1)
    endpoint = weight(constant(0), None, center)
    if kind == "origin":
        weights = [weight(level_abscissa(i), level_abscissa(2*i), center)
                   for i in range(2*residue+2, 24)]
        extra_degree = max(map(weighted_degree, endpoint))
    else:
        weights = [tuple(entry % QUARTIC for entry in
                         weight(odd_abscissa(i), level_abscissa(23-2*i), center))
                   for i in range(10-residue, -1, -1)]
        # Reflection substitutes b/s for s and multiplies by s^3.
        extra_degree = 6
    degree = 2*sum(max(map(weighted_degree, pair)) for pair in weights)+extra_degree
    return weights, endpoint, int(degree)


def coefficient_bound(kind, weights, endpoint, level):
    def norm(polynomial, s_radius, b_radius):
        return sum(abs(int(c))*s_radius**s*b_radius**b
                   for (s, _, b), c in polynomial.terms())

    b_remainder = level-B**128
    b_radius = 1
    while norm(b_remainder, 1, b_radius) > b_radius**128:
        b_radius *= 2
    quartic_remainder = QUARTIC-S**4
    s_radius = 1
    while s_radius**2 < b_radius or norm(quartic_remainder, s_radius, b_radius) > s_radius**4:
        s_radius *= 2
    path_bound = prod(sum(norm(entry, s_radius, b_radius) for entry in pair) for pair in weights)
    if kind == "origin":
        final_bound = sum(norm(entry, s_radius, b_radius) for entry in endpoint)
    else:
        # Reflection s^3*f(b/s) has norm at most s_radius^3*norm(f).
        final_bound = 3*s_radius**3
    return final_bound*path_bound**2


def verify_value(kind, weights, endpoint, level, quartic, a_value, polynomial=fmpz_poly):
    modulus, = specialize(level, a_value, polynomial)
    quartic = specialize(quartic, a_value, polynomial)
    zero, one, b = (polynomial(coefficients) for coefficients in ([], [1], [0, 1]))

    def padded(values):
        assert len(values) <= 4
        return values+[zero]*(4-len(values))

    def product(left, right):
        result = [polynomial([]) for _ in range(7)]
        for i, u in enumerate(left):
            for j, v in enumerate(right):
                if u and v:
                    result[i+j] += u*v
        for i in (6, 5, 4):
            lead = result[i] % modulus
            if lead:
                for j in range(4):
                    result[i-4+j] -= lead*quartic[j]
        return [value % modulus for value in result[:4]]

    def reflect(state):
        return [(state[3-i]*b**(3-i)) % modulus for i in range(4)]

    first = padded([one] if kind == "origin" else [-one])
    second = padded([] if kind == "origin" else [one])
    for numerator, denominator in weights:
        left = product(padded(specialize(denominator, a_value, polynomial)), first)
        right = product(padded(specialize(numerator, a_value, polynomial)), second)
        first, second = [-(u+v) % modulus for u, v in zip(left, right)], left
        if polynomial is fmpz_poly:
            content = gcd(*(int(entry.content()) for entry in first+second))
            if content > 1:
                first, second = [entry//content for entry in first], [entry//content for entry in second]
    if kind == "origin":
        numerator, denominator = (padded(specialize(p, a_value, polynomial)) for p in endpoint)
        left = product(denominator, product(first, first))
        right = product(numerator, product(second, second))
    else:
        total = [(u+v) % modulus for u, v in zip(first, second)]
        left, right = product(total, reflect(total)), product(first, reflect(first))
    assert left == right, (kind, a_value)


def root_product_grid(degree, bound, bits, prefix):
    assert 0 <= prefix <= degree+1
    values = [(i+1)//2 * (1 if i % 2 else -1) for i in range(prefix)]
    root_product = prod(max(1, abs(value)) for value in values)
    candidate = max(2**bits, degree+1)
    while root_product <= bound:
        values.append(candidate)
        root_product *= candidate
        candidate += 1
    return values


def verify_pole(kind, residue, shard, shards, values=None, prime_power=False, root_bits=None, prefix=0):
    weights, endpoint, degree = pole_data(kind, residue)
    level = primitive_level()
    # The reductions preserve the declared weights because b^128 and s^4
    # attain the respective weighted degrees and both leading terms are monic.
    assert weighted_degree(level) == 256 and (level-B**128).degrees()[2] < 128
    assert weighted_degree(QUARTIC) == 8 and (QUARTIC-S**4).degrees()[0] < 4
    polynomial = fmpz_poly
    if prime_power:
        bound = coefficient_bound(kind, weights, endpoint, level)
        prime = int(nextprime(degree))
        modulus, exponent = prime, 1
        while modulus <= 2*bound:
            modulus *= prime
            exponent += 1
        print(f"Coefficient bound below 2^{bound.bit_length()}. Working modulo {prime}^{exponent}.", flush=True)
        polynomial = fmpz_mod_poly_ctx(modulus)
    elif root_bits is not None:
        bound = coefficient_bound(kind, weights, endpoint, level)
        grid = root_product_grid(degree, bound, root_bits, prefix)
        print(f"Coefficient bound below 2^{bound.bit_length()}. Root-product grid size {len(grid)}.", flush=True)
        values = grid[shard::shards]
    weights = [(coefficients_in_a(n), coefficients_in_a(d)) for n, d in weights]
    endpoint = tuple(map(coefficients_in_a, endpoint))
    packed_level, packed_quartic = map(coefficients_in_a, (level, QUARTIC))
    if values is None:
        indices = range(shard, degree+1, shards)
        values = [(i+1)//2 * (1 if i % 2 else -1) for i in indices]
    print(f"Degree bound {degree}. Checking {len(values)} exact values.", flush=True)
    for index, a_value in enumerate(values, start=1):
        verify_value(kind, weights, endpoint, packed_level, packed_quartic, a_value, polynomial)
        if index % 100 == 0:
            print(f"Checked {index} of {len(values)} values.", flush=True)
    print(f"Verified {len(values)} values for the {kind} pole in residue {residue}.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=("origin", "odd"))
    parser.add_argument("residue", type=int, choices=(4, 5, 6, 7))
    parser.add_argument("--shard", type=int, default=0)
    parser.add_argument("--shards", type=int, default=1)
    parser.add_argument("--values", type=int, nargs="+", help="check selected values as controls")
    parser.add_argument("--prime-power", action="store_true",
                        help="use the coefficient bound to replay over a single prime power")
    parser.add_argument("--root-bits", type=int,
                        help="use a root-product certificate with extra roots of this magnitude")
    parser.add_argument("--prefix", type=int, default=0,
                        help="include this many initial points from the integer interpolation grid")
    args = parser.parse_args()
    if not 0 <= args.shard < args.shards:
        parser.error("require 0 <= shard < shards")
    if args.root_bits is not None and (args.root_bits < 1 or args.prime_power or args.values):
        parser.error("root-product replay needs positive root bits and uses exact integers")
    if args.prefix < 0 or (args.prefix and args.root_bits is None):
        parser.error("a nonnegative prefix can be included in the root-product replay")
    verify_pole(args.kind, args.residue, args.shard, args.shards, args.values, args.prime_power,
                args.root_bits, args.prefix)
