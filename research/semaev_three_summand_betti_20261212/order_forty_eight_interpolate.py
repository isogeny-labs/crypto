"""Check order-forty-eight pole cancellations by exact integer interpolation."""

from argparse import ArgumentParser
from functools import cache
from math import gcd

from flint import fmpz_poly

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


def specialize(packed, a_value):
    return [fmpz_poly([terms[b](a_value) if b in terms else 0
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
    return ([(coefficients_in_a(n), coefficients_in_a(d)) for n, d in weights],
            tuple(map(coefficients_in_a, endpoint)), int(degree))


def verify_value(kind, weights, endpoint, level, quartic, a_value):
    modulus, = specialize(level, a_value)
    quartic = specialize(quartic, a_value)
    zero, one, b = fmpz_poly(), fmpz_poly([1]), fmpz_poly([0, 1])

    def padded(values):
        assert len(values) <= 4
        return values+[zero]*(4-len(values))

    def product(left, right):
        result = [fmpz_poly() for _ in range(7)]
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
        left = product(padded(specialize(denominator, a_value)), first)
        right = product(padded(specialize(numerator, a_value)), second)
        first, second = [-(u+v) % modulus for u, v in zip(left, right)], left
        content = gcd(*(int(entry.content()) for entry in first+second))
        if content > 1:
            first, second = [entry//content for entry in first], [entry//content for entry in second]
    if kind == "origin":
        numerator, denominator = (padded(specialize(p, a_value)) for p in endpoint)
        left = product(denominator, product(first, first))
        right = product(numerator, product(second, second))
    else:
        total = [(u+v) % modulus for u, v in zip(first, second)]
        left, right = product(total, reflect(total)), product(first, reflect(first))
    assert left == right, (kind, a_value)


def verify_pole(kind, residue, shard, shards, values=None):
    weights, endpoint, degree = pole_data(kind, residue)
    level = primitive_level()
    # The reductions preserve the declared weights because b^128 and s^4
    # attain the respective weighted degrees and both leading terms are monic.
    assert weighted_degree(level) == 256 and (level-B**128).degrees()[2] < 128
    assert weighted_degree(QUARTIC) == 8 and (QUARTIC-S**4).degrees()[0] < 4
    packed_level, packed_quartic = map(coefficients_in_a, (level, QUARTIC))
    if values is None:
        indices = range(shard, degree+1, shards)
        values = [(i+1)//2 * (1 if i % 2 else -1) for i in indices]
    print(f"Degree bound {degree}. Checking {len(values)} exact values.", flush=True)
    for index, a_value in enumerate(values, start=1):
        verify_value(kind, weights, endpoint, packed_level, packed_quartic, a_value)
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
    args = parser.parse_args()
    if not 0 <= args.shard < args.shards:
        parser.error("require 0 <= shard < shards")
    verify_pole(args.kind, args.residue, args.shard, args.shards, args.values)
