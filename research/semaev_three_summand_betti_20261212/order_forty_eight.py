"""Verify transport pole cancellations and scalar fibers at doubled order forty-eight."""

from argparse import ArgumentParser
from functools import cache

from flint import fmpz_mod_poly_ctx, fq_default_ctx

from doubled_thirty_six import (
    A, B, CUBIC, G, ONE, QUARTIC, RING, S, ZERO, add, constant, divide,
    fraction, multiple, multiply, path, square, subtract, weight,
)
from first_square import prime_to_six
from order_forty_two_jump import verify_resultant_by_interpolation
from transport import regular_scalar_derivative


@cache
def primitive_level():
    def order_four_condition(index):
        numerator, denominator = multiple(index)[0]
        return fraction(numerator**2-B*denominator**2, denominator**2)[0]

    level = order_four_condition(12)
    excluded = level.gcd(order_four_condition(4))
    assert excluded.degrees() == (0, 8, 16)
    level //= excluded
    assert level.degrees() == (0, 64, 128)
    return level


def origin_coefficient(residue, center):
    weights = (weight(divide(constant(B), multiple(24-i)[0]), multiple(48-2*i)[0], center)
               for i in range(2*residue+2, 24))
    first, second = path(weights, ONE, ZERO)
    numerator, denominator = weight(constant(0), None, center)
    return denominator*first**2 - numerator*second**2


@cache
def odd_abscissa(offset):
    if offset == 0:
        return constant(S)
    abscissa, ordinate = multiple(offset)
    ordinate_product = fraction(2*CUBIC-(3*S*S+2*A*S+B)*(S-B), 2*B)
    numerator = subtract(add(constant(CUBIC), multiply(constant(G), square(ordinate))),
                         multiply(constant(2), multiply(ordinate, ordinate_product)))
    return subtract(subtract(divide(numerator, square(subtract(constant(S), abscissa))),
                             constant(A+S)), abscissa)


def reflect(polynomial):
    """Substitute s -> b/s, clearing the common denominator s^3."""
    return RING.from_dict({(3-i, j, k+i): int(value) for (i, j, k), value in polynomial.terms()})


def verify_poles(residue):
    center = divide(constant(B), multiple(23-2*residue)[0])
    level = primitive_level()
    assert not origin_coefficient(residue, center) % level
    print(f"Verified origin pole cancellation in residue {residue}.", flush=True)

    def odd_weight(offset):
        numerator, denominator = weight(odd_abscissa(offset),
                                        divide(constant(B), multiple(1+2*offset)[0]), center)
        return numerator % QUARTIC, denominator % QUARTIC

    first, second = path((odd_weight(offset) for offset in range(10-residue, -1, -1)),
                         -ONE, ONE, QUARTIC)
    # The central vertex may be unmatched or matched along one of its two edges.
    criterion = (first*reflect(second) + second*reflect(first) + second*reflect(second)) % QUARTIC
    assert not criterion % level
    print(f"Verified the odd-half paths in residue {residue}.", flush=True)


def verify_scalar_jumps():
    field = fq_default_ctx(modulus=fmpz_mod_poly_ctx(83)([2, 0, 1]+[0]*21+[1]), var="z")
    x = field([60, 80, 25, 0, 75, 26, 69, 55, 73, 77, 2, 59,
               3, 16, 0, 80, 49, 75, 26, 0, 42, 39, 53, 71])
    y = field([35, 60, 21, 24, 49, 67, 48, 41, 44, 24, 77, 57,
               69, 21, 41, 62, 17, 12, 24, 60, 5, 65, 15, 65])
    for residue in (8, 9, 10, 11):
        derivative = regular_scalar_derivative(field, (1, 18), (field(7), field(6)), (x, y), 48, residue)
        assert any(value != field(0) for row in derivative for value in row)
    print("Verified four distinct scalar jumps at doubled order forty-eight.", flush=True)


def verify_middle_poles(residue):
    center = divide(constant(B), multiple(23-2*residue)[0])
    level = primitive_level()
    content, factors = origin_coefficient(residue, center).factor()
    assert prime_to_six(content) == 1
    expected = {4: (2**512, 42, 684)}
    if residue == 9:
        expected.update({3: (2**384, 25, 512), 16: (2**2048, 168, 2736)})
    for factor, _ in factors:
        degree = factor.degrees()[1]
        if degree == 0:
            assert factor in (B, -B)
        elif degree == 1 and residue == 10:
            resultant = factor.resultant(level, 1)
            boundary = 2**128*(B-1)**171
            assert resultant in (boundary, -boundary, B**21*boundary, -B**21*boundary)
        else:
            verify_resultant_by_interpolation(factor, level, expected[degree])
    print(f"Verified the genuine origin pole in residue {residue}.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--residue", type=int, choices=(4, 5, 6, 7), nargs="+", default=(7,))
    modes.add_argument("--scalar-only", action="store_true")
    modes.add_argument("--middle", type=int, choices=(9, 10), nargs="+")
    args = parser.parse_args()
    if args.middle:
        for residue in args.middle:
            verify_middle_poles(residue)
    elif not args.scalar_only:
        for residue in args.residue:
            verify_poles(residue)
    verify_scalar_jumps()
