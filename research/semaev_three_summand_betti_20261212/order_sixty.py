"""Check the initial ranks and simple scalar fibers at doubled order sixty."""

from argparse import ArgumentParser

from flint import fmpz_mod_poly_ctx, fmpz_poly, fq_default_ctx, nmod

from doubled_thirty_six import A, B, S, fraction, multiple
from even_middle import pole_factors
from initial_row_replay import verify
from order_forty_eight_interpolate import verify_pole
from order_fifty_four import resultant_order_bound, verify_origin_grid
from order_forty_two_jump import coefficients_in_a
from transport import curve_add, regular_scalar_derivative


def verify_scalar_jumps():
    modulus = fmpz_mod_poly_ctx(239)([-7, 0, 1])
    field = fq_default_ctx(modulus=modulus, var="z")
    target = field(3), field(204)
    difference = field(18), field([0, 172])
    for residue in range(10, 15):
        derivative = regular_scalar_derivative(field, (1, 0), target, difference, 60, residue)
        assert any(entry for row in derivative for entry in row)
    print("Verified five simple scalar fibers at doubled order sixty.", flush=True)


def verify_initial_ranks():
    prime, curve_a, curve_b, x, y = 113, 1, 16, 14, 66
    target = nmod(x, prime), nmod(y, prime)
    multiple = target
    for _ in range(119):
        assert multiple is not None
        multiple = curve_add(multiple, target, nmod(curve_a, prime))
    assert multiple is None
    for base in (14, 17, 20, 23, 26, 29):
        verify(prime, curve_a, curve_b, x, y, base, 0)


def primitive_level():
    def order_four_condition(index):
        x, denominator = multiple(index)[0]
        condition, _ = fraction(x*x-B*denominator*denominator, denominator*denominator)
        return condition

    level = order_four_condition(15)
    for index in (3, 5):
        level //= level.gcd(order_four_condition(index))
    assert level.degrees() == (0, 96, 192)
    return level


def verify_outer_pole():
    factors, excluded = pole_factors(9)
    candidates = []
    for factor, _ in factors:
        if factor.degrees()[1] == 9:
            candidates.append(factor)
        else:
            assert factor in (B, -B) or any(not predicate % factor for predicate in excluded)
    assert len(candidates) == 2

    level = primitive_level()
    centered_level = level.compose(S, A-2*(B+1), (B+1)**2)
    at_two = fmpz_poly([coefficient(2) for coefficient in coefficients_in_a(level)])
    assert at_two.degree() == 96
    exponents = []
    for factor in candidates:
        order = resultant_order_bound(factor, level)
        exponents.append(order)
        centered = factor.compose(S, A-2*(B+1), (B+1)**2)
        assert resultant_order_bound(centered, centered_level) == 2304
        assert -resultant_order_bound(factor, level, -1) == order+2304
        control = fmpz_poly([coefficient(2) for coefficient in coefficients_in_a(factor)])
        assert control.degree() == 9
        assert abs(int(control.resultant(at_two))) == 2**(1728+int(order))
    assert sorted(exponents) == [137, 151]
    print("Verified the distance-nine origin pole at doubled order sixty.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--initial", action="store_true", help="check the six initial square-map fixtures")
    modes.add_argument("--outer-pole", action="store_true", help="check the distance-nine pole resultants")
    modes.add_argument("--origin-grid", type=int, choices=range(4, 10), help="check an origin cancellation")
    modes.add_argument("--odd-grid", type=int, choices=range(4, 10), help="check an odd-half cancellation")
    parser.add_argument("--values", type=int, nargs="+", help="check selected interpolation values")
    parser.add_argument("--shard", type=int, default=0)
    parser.add_argument("--shards", type=int, default=1)
    parser.add_argument("--root-sign", type=int, choices=(-1, 1), help="use the signed linear origin identity")
    parser.add_argument("--root-bits", type=int, help="use a root-product certificate with larger samples")
    parser.add_argument("--prefix", type=int, default=0, help="include this many small samples in a root-product grid")
    args = parser.parse_args()
    if not 0 <= args.shard < args.shards:
        parser.error("require 0 <= shard < shards")
    if args.root_sign is not None and args.origin_grid is None:
        parser.error("a root sign requires --origin-grid")
    if args.root_bits is not None and (args.root_bits < 1 or args.values or
                                      (args.origin_grid is None and args.odd_grid is None)):
        parser.error("a positive root magnitude requires a grid without selected values")
    if args.prefix < 0 or (args.prefix and args.root_bits is None):
        parser.error("a nonnegative prefix can be included in a root-product grid")
    if args.initial:
        verify_initial_ranks()
    elif args.outer_pole:
        verify_outer_pole()
    elif args.root_sign is not None:
        verify_origin_grid(args.origin_grid, args.shard, args.shards, args.values, args.root_sign,
                           half_period=30, level_polynomial=primitive_level,
                           root_bits=args.root_bits, prefix=args.prefix)
    elif args.origin_grid is not None or args.odd_grid is not None:
        kind, residue = ("origin", args.origin_grid) if args.origin_grid is not None else ("odd", args.odd_grid)
        verify_pole(kind, residue, args.shard, args.shards, args.values,
                    root_bits=args.root_bits, prefix=args.prefix, half_period=30, level_polynomial=primitive_level)
    else:
        verify_scalar_jumps()
