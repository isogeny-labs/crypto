"""Certify the remaining transport ranks at doubled order thirty-six."""

from functools import cache

from flint import fmpz_mod_poly_ctx, fmpz_mpoly_ctx, fq_default_ctx

from first_square import prime_to_six
from transport import regular_scalar_derivative


RING = fmpz_mpoly_ctx.get(("s", "a", "b"))
S, A, B = RING.gens()
ONE, ZERO = RING.constant(1), RING.constant(0)
G = 1+A+B
CUBIC = S*(S*S+A*S+B)
QUARTIC = (S*S-B)**2-4*B*CUBIC


def fraction(numerator, denominator=ONE):
    common = numerator.gcd(denominator)
    return numerator//common, denominator//common


def add(left, right):
    return fraction(left[0]*right[1]+right[0]*left[1], left[1]*right[1])


def subtract(left, right):
    return fraction(left[0]*right[1]-right[0]*left[1], left[1]*right[1])


def multiply(left, right):
    return fraction(left[0]*right[0], left[1]*right[1])


def divide(left, right):
    return fraction(left[0]*right[1], left[1]*right[0])


def square(value):
    return multiply(value, value)


def constant(value):
    return value*ONE, ONE


@cache
def multiple(index):
    # The ordinate is measured in units of the ordinate of the marked point.
    if index == 1:
        return constant(1), constant(1)
    x, y = multiple(index//2)
    derivative = add(add(multiply(constant(3), square(x)), multiply(constant(2*A), x)), constant(B))
    slope = divide(derivative, multiply(constant(2*G), y))
    u = subtract(subtract(multiply(constant(G), square(slope)), constant(A)), multiply(constant(2), x))
    v = subtract(multiply(slope, subtract(x, u)), y)
    if index % 2:
        slope = divide(subtract(v, constant(1)), subtract(u, constant(1)))
        next_x = subtract(subtract(multiply(constant(G), square(slope)), constant(A+1)), u)
        return next_x, subtract(multiply(slope, subtract(u, next_x)), v)
    return u, v


@cache
def primitive_level():
    n9, d9 = multiple(9)[0]
    level = fraction(n9*n9-B*d9*d9, d9*d9)[0]
    n3, d3 = multiple(3)[0]
    lower = fraction(n3*n3-B*d3*d3, d3*d3)[0]
    excluded = level.gcd(lower)
    assert excluded.degrees() == (0, 4, 9)
    primitive = level//excluded
    assert primitive.degrees() == (0, 36, 72)
    return primitive


def weight(x, doubled, center):
    ratio = divide(subtract(x, constant(1)), subtract(x, center))
    if doubled is not None:
        ratio = multiply(ratio, divide(subtract(doubled, center), subtract(doubled, constant(1))))
    return ratio


def path(weights, first, second, modulus=None):
    for numerator, denominator in weights:
        first, second = -(denominator*first+numerator*second), denominator*first
        if modulus is not None:
            first %= modulus
            second %= modulus
        common = first.gcd(second)
        first, second = first//common, second//common
    return first, second


def origin_coefficient(residue, center):
    weights = (weight(divide(constant(B), multiple(18-i)[0]), multiple(36-2*i)[0], center)
               for i in range(2*residue+2, 18))
    first, second = path(weights, ONE, ZERO)
    numerator, denominator = weight(constant(0), None, center)
    return denominator*first*first-numerator*second*second


def verify_rank_two(residue):
    level = primitive_level()
    center = divide(constant(B), multiple(17-2*residue)[0])
    assert not (origin_coefficient(residue, center) % level)

    # The point with abscissa S doubles to the sum of the marked point and the cyclic
    # two-torsion point. Its ordinate times the marked ordinate is this rational value.
    ordinate_product = fraction(2*CUBIC-(3*S*S+2*A*S+B)*(S-B), 2*B)

    def odd_weight(offset):
        if not offset:
            x = constant(S)
        else:
            abscissa, ordinate = multiple(abs(offset))
            if offset < 0:
                ordinate = multiply(constant(-1), ordinate)
            numerator = subtract(add(constant(CUBIC), multiply(constant(G), square(ordinate))),
                                 multiply(constant(2), multiply(ordinate, ordinate_product)))
            x = subtract(subtract(divide(numerator, square(subtract(constant(S), abscissa))),
                                  constant(A+S)), abscissa)
        n, d = weight(x, divide(constant(B), multiple(abs(1+2*offset))[0]), center)
        return n % QUARTIC, d % QUARTIC

    first, _ = path((odd_weight(9-i) for i in range(residue+2, 18-residue)), -ONE, ONE, QUARTIC)
    assert not (first % level)
    print(f"Verified both pole cancellations in residue {residue}.", flush=True)


def verify_middle_ranks():
    expected = {
        6: {4: (2**288*3**4, 24, 384), 16: (2**1152, 96, 1536), 3: (2**216, 15, 288)},
        7: {4: (2**288*3**4, 24, 384)},
    }
    level = primitive_level()
    for residue in (6, 7):
        center = divide(constant(B), multiple(17-2*residue)[0])
        content, factors = origin_coefficient(residue, center).factor()
        assert prime_to_six(content) == 1
        for factor, _ in factors:
            degree = factor.degrees()[1]
            if degree == 0:
                assert factor == B
                continue
            resultant = factor.resultant(level, 1)
            if degree == 1:
                candidates = (2**72*(B-1)**96, 2**72*B**12*(B-1)**96)
            else:
                scale, power_b, power_boundary = expected[residue][degree]
                candidates = (scale*B**power_b*(B-1)**power_boundary,)
            assert any(resultant in (value, -value) for value in candidates)
    print("Verified the unit resultants in residues six and seven.", flush=True)

    field = fq_default_ctx(modulus=fmpz_mod_poly_ctx(61)([2]+[0]*35+[1]), var="z")
    x = field([52, 55, 14, 50, 16, 46, 18, 15, 40, 39, 30, 48, 13, 32, 54, 10, 30, 17,
               58, 11, 25, 43, 29, 14, 16, 30, 12, 20, 13, 15, 17, 43, 29, 6, 57, 8])
    y = field([59, 3, 25, 58, 42, 25, 42, 46, 54, 51, 16, 26, 17, 45, 21, 52, 19, 12,
               21, 57, 39, 43, 38, 22, 11, 31, 24, 57, 21, 14, 23, 22, 2, 4, 19, 30])
    for residue in (6, 7, 8):
        derivative = regular_scalar_derivative(field, (1, 14), (field(10), field(29)), (x, y), 36, residue)
        assert any(value != field(0) for row in derivative for value in row)
    print("Verified the three distinct simple regular rank jumps.", flush=True)


if __name__ == "__main__":
    for residue in (4, 5):
        verify_rank_two(residue)
    verify_middle_ranks()
