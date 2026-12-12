"""Certify the middle transport ranks and scalar jumps at doubled order 42."""

from argparse import ArgumentParser

from flint import fmpz_mod_poly_ctx, fmpz_poly, fq_default_ctx

from doubled_thirty_six import A, B, ONE, ZERO, constant, divide, fraction, multiple, path, weight
from transport import regular_scalar_derivative


LOWER_ORDER = 4*A*B + 3*B*B + 6*B - 1


def primitive_level():
    numerator, denominator = multiple(7)[0]
    level, _ = fraction(
        numerator**4 - 6*B*numerator**2*denominator**2
        - 4*A*B*numerator*denominator**3 - 3*B**2*denominator**4,
        denominator**4,
    )
    assert not level % LOWER_ORDER
    level //= LOWER_ORDER
    assert level.degrees() == (0, 48, 96)
    return level


def pole_numerator(residue):
    center = divide(constant(B), multiple(20-2*residue)[0])
    weights = (weight(divide(constant(B), multiple(21-i)[0]), multiple(42-2*i)[0], center)
               for i in range(2*residue+2, 21))
    first, second = path(weights, ONE, ZERO)
    numerator, denominator = weight(constant(0), None, center)
    return denominator*first**2 - numerator*second**2


def coefficients_in_a(polynomial):
    _, a_degree, b_degree = polynomial.degrees()
    coefficients = [[0]*(b_degree+1) for _ in range(a_degree+1)]
    for (s_degree, a_degree, b_degree), coefficient in polynomial.terms():
        assert s_degree == 0
        coefficients[a_degree][b_degree] = int(coefficient)
    return [fmpz_poly(row) for row in coefficients]


def verify_resultant_by_interpolation(factor, level, exponents):
    scale, b_power, boundary_power = exponents
    factor_coefficients = coefficients_in_a(factor)
    level_coefficients = coefficients_in_a(level)
    m, n = len(factor_coefficients)-1, len(level_coefficients)-1
    bound = n*factor.degrees()[2] + m*level.degrees()[2]
    assert b_power + boundary_power <= bound

    def specialized_resultant(b):
        f = fmpz_poly([coefficient(b) for coefficient in factor_coefficients])
        g = fmpz_poly([coefficient(b) for coefficient in level_coefficients])
        if not f or not g or (f.degree() < m and g.degree() < n):
            return 0
        # Keep the size of the Sylvester matrix fixed as leading coefficients vanish.
        if f.degree() < m:
            lost = m-f.degree()
            return f.resultant(g)*(-1)**(lost*n)*g.leading_coefficient()**lost
        if g.degree() < n:
            return f.resultant(g)*f.leading_coefficient()**(n-g.degree())
        return f.resultant(g)

    sample = specialized_resultant(2)
    assert abs(sample) == scale*2**b_power
    signed_scale = scale if sample > 0 else -scale
    for index in range(bound+1):
        b = (-1)**index*((index+1)//2)
        assert specialized_resultant(b) == signed_scale*b**b_power*(b-1)**boundary_power, (m, b)


def verify_exterior_rank(residue):
    level = primitive_level()
    content, factors = pole_numerator(residue).factor()
    assert abs(content) == 1
    expected = {9: (2**864, 68, 1152)}
    if residue == 7:
        expected.update({1: (2**96, 0, 128), 4: (2**384, 31, 512), 24: (2**2304, 182, 3072)})
    factors = [factor for factor, _ in factors if factor not in (LOWER_ORDER, -LOWER_ORDER)]
    assert sorted(factor.degrees()[1] for factor in factors) == sorted(expected)
    for factor in factors:
        degree = factor.degrees()[1]
        powers = expected[degree]
        if degree in (4, 24):
            verify_resultant_by_interpolation(factor, level, powers)
        else:
            scale, b_power, boundary_power = powers
            resultant = factor.resultant(level, 1)
            expected_resultant = scale*B**b_power*(B-1)**boundary_power
            assert resultant in (expected_resultant, -expected_resultant)
    print(f"Verified the universal exterior rank in residues {residue} and {20-residue}.", flush=True)


def verify_origin_cancellations():
    level = primitive_level()
    for residue in (4, 5, 6):
        assert not pole_numerator(residue) % level
        print(f"Verified origin pole cancellation in residue {residue}.", flush=True)


def verify_scalar_jumps():
    field = fq_default_ctx(modulus=fmpz_mod_poly_ctx(73)([5]+[0]*6+[1]+[0]*34+[1]), var="z")
    x = field([34, 41, 68, 42, 52, 9, 7, 48, 70, 59, 27, 34, 10, 40, 12, 37, 9, 69,
               27, 18, 27, 16, 33, 26, 63, 15, 41, 9, 37, 65, 43, 67, 29, 29, 12, 37, 71, 20, 22, 43, 59, 62])
    y = field([54, 16, 65, 45, 9, 26, 24, 69, 54, 16, 16, 55, 42, 53, 65, 44, 8, 68,
               52, 69, 36, 43, 29, 59, 63, 23, 11, 22, 69, 24, 35, 16, 37, 7, 20, 6, 53, 46, 17, 66, 65, 5])
    for residue in (7, 8, 9, 10):
        derivative = regular_scalar_derivative(field, (1, 8), (field(4), field(21)), (x, y), 42, residue)
        assert any(value != field(0) for row in derivative for value in row)
    print("Verified four regular scalar fibers with nonzero derivative at doubled order 42.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--residue", type=int, choices=(7, 8), nargs="+", default=(7, 8))
    modes.add_argument("--origin-only", action="store_true", help="check the three remaining origin paths")
    args = parser.parse_args()
    if args.origin_only:
        verify_origin_cancellations()
    else:
        for residue in args.residue:
            verify_exterior_rank(residue)
        verify_scalar_jumps()
