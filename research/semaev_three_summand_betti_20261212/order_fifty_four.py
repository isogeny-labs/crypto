"""Replay simple scalar fibers in the middle residues at doubled order fifty-four."""

from argparse import ArgumentParser
from fractions import Fraction
from functools import cache
from math import gcd

from flint import fmpz_mod_poly_ctx, fmpz_poly, fq_default_ctx

from doubled_thirty_six import (
    A, B, ONE, S, ZERO, constant, divide, fraction, multiple, multiply, path, subtract, weight,
)
from level_remainder import vanishes
from order_forty_eight_interpolate import coefficients_in_a as pack_coefficients_in_a
from order_forty_eight_interpolate import specialize, weighted_degree
from order_forty_two_jump import LOWER_ORDER, coefficients_in_a
from order_forty_two_odd import verify as verify_odd
from transport import regular_scalar_derivative


@cache
def primitive_level():
    numerator, denominator = multiple(9)[0]
    level, _ = fraction(
        numerator**4 - 6*B*numerator**2*denominator**2
        - 4*A*B*numerator*denominator**3 - 3*B**2*denominator**4,
        denominator**4,
    )
    assert level.degrees() == (0, 81, 162)
    return level


def newton_root_orders(polynomial, sign):
    orders = {}
    for (_, i, j), _ in polynomial.terms():
        i, j = int(i), int(j)
        orders[i] = min(orders.get(i, sign*j), sign*j)
    hull = []
    for i, order in sorted(orders.items()):
        while len(hull) >= 2:
            x, y = hull[-2]
            u, v = hull[-1]
            if (v-y)*(i-u) < (order-v)*(u-x):
                break
            hull.pop()
        hull.append((i, order))
    roots = []
    for (i, v), (j, w) in zip(hull, hull[1:]):
        roots.extend([Fraction(v-w, j-i)]*(j-i))
    return hull[-1][1], hull[0][0], roots


def resultant_order_bound(left, right, sign=1):
    left_leading, left_zero, left_roots = newton_root_orders(left, sign)
    right_leading, right_zero, right_roots = newton_root_orders(right, sign)
    assert not (left_zero and right_zero)
    left_degree, right_degree = left_zero+len(left_roots), right_zero+len(right_roots)
    return (left_leading*right_degree + right_leading*left_degree
            + left_zero*sum(right_roots) + right_zero*sum(left_roots)
            + sum(min(a, b) for a in left_roots for b in right_roots))


@cache
def centered_level():
    return primitive_level().compose(S, A-2*(B+1), (B+1)**2)


def verify_resultant(factor, content, b_order, unit_order):
    level = primitive_level()
    assert resultant_order_bound(factor, level) == b_order
    # b=(1+t)^2 preserves the order at b=1. Center a at -2(1+t)
    # to compare root orders around the singular branch.
    centered = factor.compose(S, A-2*(B+1), (B+1)**2)
    assert resultant_order_bound(centered, centered_level()) == unit_order
    assert -resultant_order_bound(factor, level, -1) == b_order+unit_order
    left = fmpz_poly([coefficient(2) for coefficient in coefficients_in_a(factor)])
    right = fmpz_poly([coefficient(2) for coefficient in coefficients_in_a(level)])
    assert left.degree() == factor.degrees()[1] and right.degree() == level.degrees()[1]
    assert abs(int(left.resultant(right))) == content*2**b_order


def verify_middle_poles(distance):
    center = divide(constant(B), multiple(distance)[0])
    weights = (weight(divide(constant(B), multiple(i)[0]), multiple(2*i)[0], center)
               for i in range(distance-1, 0, -1))
    first, second = path(weights, ONE, ZERO)
    numerator, denominator = weight(constant(0), None, center)
    pole = denominator*first**2 - numerator*second**2
    content, factors = pole.factor()
    assert abs(content) == 1
    expected = {4: [1, 9], 6: [1, 1, 4, 9, 24], 8: [1, 9, 24, 48]}
    assert sorted(factor.degrees()[1] for factor, _ in factors) == expected[distance]
    powers = {
        1: (2**162, 0, 216),
        4: (2**648, 54, 864),
        9: (2**1458*3**9, 117, 1944),
        24: (2**3888, 314, 5184),
        48: (2**7776, 634, 10368),
    }
    for factor, _ in factors:
        if factor in (LOWER_ORDER, -LOWER_ORDER):
            verify_resultant(factor, 2**162*3, 27, 216)
        else:
            verify_resultant(factor, *powers[factor.degrees()[1]])
    print(f"Verified the genuine origin poles at distance {distance} from the half-period.", flush=True)


@cache
def level_abscissa(index):
    index = min(index % 54, -index % 54)
    assert index
    if index == 27:
        return constant(0)
    if index > 13:
        return divide(constant(B), multiple(27-index)[0])
    return multiple(index)[0]


def origin_path(residue):
    center = level_abscissa(2*residue+1)
    weights = [weight(level_abscissa(i), level_abscissa(2*i), center)
               for i in range(2*residue+2, 27)]
    return weights, weight(constant(0), None, center)


def origin_square_root(residue):
    # x(P+Q)x(P-Q)=((x(P)x(Q)-b)/(x(P)-x(Q)))^2 and x(P-Q)=1.
    left, right = level_abscissa(residue+1), level_abscissa(residue)
    return divide(subtract(multiply(left, right), constant(B)), subtract(left, right))


def verify_origin(residue, direct=False):
    weights, (numerator, denominator) = origin_path(residue)
    first, second = path(weights, ONE, ZERO)
    level = primitive_level()
    if direct:
        assert not (denominator*first**2 - numerator*second**2) % level
    else:
        assert vanishes(level, ((1, (denominator, first, first)),
                                (-1, (numerator, second, second))))
    print(f"Verified origin pole cancellation in residue {residue}.", flush=True)


def verify_split_origin(residue, root_sign):
    weights, _ = origin_path(residue)
    half = len(weights)//2
    first, second = path(weights[:half], ONE, ZERO)
    left, right = origin_square_root(residue)
    right *= root_sign
    for numerator, denominator in reversed(weights[half:]):
        left, right = denominator*(right-left), -numerator*left
        common = left.gcd(right)
        left, right = left//common, right//common
    assert vanishes(primitive_level(), ((1, (left, first)), (1, (right, second))))
    print(f"Verified the split linear origin identity in residue {residue}.", flush=True)


def primitive_origin_weights(weights):
    # The second path value is the preceding first value times factor.
    factor = ONE
    primitive = []
    for numerator, denominator in weights:
        common = denominator.gcd(factor)
        adjusted_numerator = numerator*(factor//common)
        factor = denominator//common
        primitive.append((adjusted_numerator, factor))
    return primitive, factor


def verify_origin_grid(residue, shard=0, shards=1, values=None, root_sign=None):
    weights, endpoint = origin_path(residue)
    weights, last_factor = primitive_origin_weights(weights)
    if root_sign is None:
        numerator, denominator = endpoint
        endpoint = numerator*last_factor**2, denominator
    else:
        numerator, denominator = origin_square_root(residue)
        endpoint = numerator, denominator*last_factor
    level = primitive_level()
    # Reduction in b preserves the (1,2) weight of every numerator.
    assert weighted_degree(level) == 324 and (level+3*B**162).degrees()[2] < 162
    first_degree, second_degree = weighted_degree(weights[0][1]), 0
    for numerator, denominator in weights[1:]:
        first_degree, second_degree = max(first_degree+weighted_degree(denominator),
                                         second_degree+weighted_degree(numerator)), first_degree
    numerator_degree, denominator_degree = map(weighted_degree, endpoint)
    if root_sign is None:
        degree = max(2*first_degree+denominator_degree, 2*second_degree+numerator_degree)
    else:
        degree = max(first_degree+numerator_degree, second_degree+denominator_degree)

    def pack_pair(pair):
        # Substitute b=t/3 and clear the same denominator in both entries.
        power = max(entry.degrees()[2] for entry in pair)
        packed = (pack_coefficients_in_a(entry)[0] for entry in pair)
        packed = [{j: coefficient*3**(power-j) for j, coefficient in entry.items()} for entry in packed]
        return packed, 3**power

    packed_weights = list(map(pack_pair, weights))
    packed_endpoint, _ = pack_pair(endpoint)
    packed_level = [{j: -coefficient*3**(161-j) for j, coefficient in
                     pack_coefficients_in_a(level+3*B**162)[0].items()} | {162: fmpz_poly([1])}]
    if values is None:
        values = [(i+1)//2 * (1 if i % 2 else -1) for i in range(shard, degree+1, shards)]
    print(f"Origin residue {residue}: degree bound {degree}, checking {len(values)} values.", flush=True)
    for index, value in enumerate(values, start=1):
        modulus, = specialize(packed_level, value, fmpz_poly)
        first, second = fmpz_poly([1]), fmpz_poly()
        for (packed_numerator, packed_denominator), step_scale in packed_weights:
            numerator = specialize([packed_numerator], value, fmpz_poly)[0]
            denominator = specialize([packed_denominator], value, fmpz_poly)[0]
            first, second = -(denominator*first+numerator*second) % modulus, step_scale*first
            common = gcd(int(first.content()), int(second.content()))
            if common > 1:
                first, second = first//common, second//common
        numerator, denominator = (specialize([entry], value, fmpz_poly)[0] for entry in packed_endpoint)
        if root_sign is None:
            remainder = denominator*(first**2 % modulus)-numerator*(second**2 % modulus)
        else:
            remainder = numerator*first + root_sign*denominator*second
        assert not remainder % modulus, value
        if index % 100 == 0:
            print(f"Checked {index} exact specializations.", flush=True)
    print(f"Verified all {len(values)} selected origin specializations in residue {residue}.", flush=True)


def verify_scalar_jumps():
    modulus = fmpz_mod_poly_ctx(107)([2, 103, 1])
    field = fq_default_ctx(modulus=modulus, var="z")
    target = field(2), field(44)
    difference_point = field(58), field([2, 106])
    for residue in range(9, 14):
        derivative = regular_scalar_derivative(
            field, (1, 0), target, difference_point, 54, residue
        )
        assert any(entry != field(0) for row in derivative for entry in row)
    print("Verified five simple scalar fibers at doubled order fifty-four.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--distance-four", action="store_true", help="check the distance-four pole resultant")
    modes.add_argument("--middle-poles", type=int, choices=(4, 6, 8), nargs="+",
                       help="verify origin poles at the selected distances")
    modes.add_argument("--origin", type=int, choices=range(4, 9), nargs="+",
                       help="verify cancellations at the origin")
    modes.add_argument("--origin-grid", type=int, choices=range(4, 9),
                       help="verify an origin cancellation by exact interpolation")
    modes.add_argument("--odd", type=int, choices=range(4, 9), nargs="+",
                       help="verify cancellations at an odd half")
    modes.add_argument("--odd-grid", type=int, choices=range(4, 9),
                       help="verify an odd-half cancellation by exact interpolation")
    parser.add_argument("--direct", action="store_true", help="divide the expanded pole expression")
    parser.add_argument("--root-sign", type=int, choices=(-1, 1), help="use the signed linear origin identity")
    parser.add_argument("--shard", type=int, default=0)
    parser.add_argument("--shards", type=int, default=1)
    parser.add_argument("--values", type=int, nargs="+", help="check selected interpolation values")
    args = parser.parse_args()
    if not 0 <= args.shard < args.shards:
        parser.error("require 0 <= shard < shards")
    if (args.shards != 1 or args.values) and args.origin_grid is None and args.odd_grid is None:
        parser.error("shards and selected values require an interpolation grid")
    if args.root_sign is not None and args.origin is None and args.origin_grid is None:
        parser.error("a root sign requires --origin or --origin-grid")
    if args.distance_four:
        verify_middle_poles(4)
    elif args.middle_poles:
        for distance in args.middle_poles:
            verify_middle_poles(distance)
    elif args.origin:
        for residue in args.origin:
            if args.root_sign is None:
                verify_origin(residue, direct=args.direct)
            else:
                verify_split_origin(residue, args.root_sign)
    elif args.origin_grid is not None:
        verify_origin_grid(args.origin_grid, args.shard, args.shards, args.values, args.root_sign)
    elif args.odd:
        verify_odd(args.odd, half_period=27, level_polynomial=primitive_level, reduce_factors=not args.direct)
    elif args.odd_grid is not None:
        verify_odd([args.odd_grid], half_period=27, level_polynomial=primitive_level,
                   grid=(args.shard, args.shards, args.values))
    else:
        verify_scalar_jumps()
