"""Compute the exact graded Betti table of one prime-field certificate module."""

from argparse import ArgumentParser
from collections import defaultdict
from csv import DictReader
from functools import cache
from itertools import combinations_with_replacement, product
from math import isqrt
from pathlib import Path

from flint import fmpz_mod_ctx
from sympy import factorint, isprime

from initial_row_replay import square_rank_from_quadrics
from transport import curve_add


def norm_quadrics(curve_a, x, y):
    return (
        {(0, 1, 1): 2*y, (0, 0, 2): -(3*x*x+curve_a)},
        {(0, 2, 0): 1, (1, 0, 1): 2*y, (0, 0, 2): -3*x},
        {(1, 1, 0): 2, (0, 0, 2): -1},
        {(2, 0, 0): 1},
    )


def point_multiple(point, scalar, curve_a):
    result = None
    while scalar:
        if scalar % 2:
            result = curve_add(result, point, curve_a)
        scalar //= 2
        if scalar:
            point = curve_add(point, point, curve_a)
    return result


def translation_order(prime, curve_a, x, y, supplied=None):
    field = fmpz_mod_ctx(prime)
    a = field(curve_a)
    target = field(x), field(y)
    alpha = curve_add(target, target, a)
    bound = prime+1+isqrt(4*prime)
    if supplied is not None:
        if not 2 <= supplied <= bound or point_multiple(alpha, supplied, a) is not None:
            raise ValueError("the supplied translation order is incorrect")
        if any(point_multiple(alpha, supplied//factor, a) is None for factor in factorint(supplied)):
            raise ValueError("the supplied translation order is incorrect")
        return supplied

    point = alpha
    for order in range(2, bound+1):
        point = curve_add(point, alpha, a)
        if point is None:
            return order
    raise ArithmeticError("the translation order exceeds the Hasse bound")


def slope_defect(index, order, initial_defect):
    quotient, residue = divmod(index, order)
    initial = initial_defect(residue)
    if not quotient:
        return initial

    dual = initial_defect(order-1-residue)
    rank = max(initial, dual)
    if not rank:
        return 0
    if initial == dual == 1:
        shifted = initial_defect(residue+order)
        rank = shifted-1
    elif initial == rank:
        shifted = 2*rank
    elif initial+dual == rank:
        shifted = initial+rank
    else:
        shifted = initial_defect(residue+order)
    assert max(initial, dual) <= rank <= min(2, initial+dual)
    assert 2*initial <= shifted <= initial+rank
    return shifted+(quotient-1)*rank


def betti_table(prime, curve_a, curve_b, x, y, base, order=None):
    if prime <= 3 or not isprime(prime) or base < 3:
        raise ValueError("require a prime above three and a base degree of at least three")
    if (4*curve_a**3+27*curve_b**2) % prime == 0:
        raise ValueError("the elliptic curve is singular")
    if y % prime == 0 or (y*y-x**3-curve_a*x-curve_b) % prime:
        raise ValueError("the target must be a finite point outside the two-torsion")
    order = translation_order(prime, curve_a, x, y, order)
    r = base-2
    first = 4*r//3
    n = (r+2)//3
    exceptional = (2*n) % order == 0
    if r % 3 == 1:
        h = n//order-int(n % order == 0) if exceptional else 0
        return [(first, n+1+h, 0), (first+1, 4*n-1-3*h, 0),
                (first+2, 0, 5*n-3-3*h), (first+3, 0, h)]
    if r % 3 == 2:
        t = 1+n//order if exceptional else 0
        return [(first, t, 0), (first+1, 5*n+3-3*t, 0),
                (first+2, 0, 4*n+1-3*t), (first+3, 0, n+t-1)]

    quadrics = norm_quadrics(curve_a, x, y)

    @cache
    def initial_defect(index):
        if index <= 3:
            return int(order % 6 == 0 and 1 <= order//6 <= index)
        rank, size = square_rank_from_quadrics(prime, quadrics, 3*index+2)
        return size-rank

    defect = slope_defect(n, order, initial_defect)
    return [(first, 3*n+3, 0), (first+1, defect, defect), (first+2, 0, 3*n)]


def verify_fixtures():
    fixtures = defaultdict(dict)
    fields = ("p", "a", "curve_b", "target_x", "target_y", "base_degree", "translation_order")
    with Path(__file__).with_name("replay.csv").open() as source:
        for row in DictReader(source):
            case = tuple(int(row[field]) for field in fields)
            fixtures[case][int(row["row_degree"])] = int(row["generators"]), int(row["syzygies"])
    for case, expected in fixtures.items():
        actual = {degree: (generators, syzygies) for degree, generators, syzygies in betti_table(*case)}
        assert all(actual.get(degree, (0, 0)) == counts for degree, counts in expected.items()), case
    assert betti_table(7, 3, 1, 2, 1, 59, 6) == [(76, 60, 0), (77, 4, 4), (78, 0, 57)]
    assert square_rank_from_quadrics(2**89-1, norm_quadrics(0, 0, 1), 5) == (18, 18)
    paired_count = 0
    for rank in range(3):
        splittings = list(combinations_with_replacement((-2, -1, 0), rank))
        for left, right in product(splittings, repeat=2):
            if sum(left)+sum(right) < -rank:
                continue

            def expected_defect(index):
                period, residue = divmod(index, 6)
                splits = {1: left, 4: right}
                return sum(max(0, period+degree+1) for degree in splits[residue])

            for index in (1, 4, 7, 10, 13, 16, 19, 22):
                assert slope_defect(index, 6, expected_defect) == expected_defect(index)
            paired_count += 1
    print(f"Matched {sum(map(len, fixtures.values()))} exact rows across {len(fixtures)} fixtures.")
    print(f"All {paired_count} allowed paired splitting cases passed.")
    print("Periodic extrapolation and wide-prime arithmetic passed.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("target", type=int, nargs="*", metavar="N", help="p, curve a, curve b, target x, target y, base degree")
    parser.add_argument("--translation-order", type=int, help="supply and verify the order of the doubled target")
    parser.add_argument("--fixtures", action="store_true", help="verify the stored fixtures and periodic extrapolation")
    args = parser.parse_args()
    if args.fixtures:
        if args.target or args.translation_order is not None:
            parser.error("fixture replay takes no target or translation order")
        verify_fixtures()
    else:
        if len(args.target) != 6:
            parser.error("supply p, curve a, curve b, target x, target y, and base degree")
        try:
            table = betti_table(*args.target, order=args.translation_order)
        except ValueError as error:
            parser.error(str(error))
        print("degree,generators,first_syzygies")
        for row in table:
            print(*row, sep=",")
