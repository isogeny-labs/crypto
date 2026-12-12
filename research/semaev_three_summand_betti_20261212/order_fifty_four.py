"""Replay simple scalar fibers in the middle residues at doubled order fifty-four."""

from argparse import ArgumentParser

from flint import fmpz_mod_poly_ctx, fq_default_ctx

from doubled_thirty_six import A, B, ONE, ZERO, constant, divide, fraction, multiple, path, weight
from order_forty_two_jump import LOWER_ORDER, verify_resultant_by_interpolation
from transport import regular_scalar_derivative


def primitive_level():
    numerator, denominator = multiple(9)[0]
    level, _ = fraction(
        numerator**4 - 6*B*numerator**2*denominator**2
        - 4*A*B*numerator*denominator**3 - 3*B**2*denominator**4,
        denominator**4,
    )
    assert level.degrees() == (0, 81, 162)
    return level


def verify_distance_four():
    center = divide(constant(B), multiple(4)[0])
    weights = (weight(divide(constant(B), multiple(i)[0]), multiple(2*i)[0], center)
               for i in (3, 2, 1))
    first, second = path(weights, ONE, ZERO)
    numerator, denominator = weight(constant(0), None, center)
    pole = denominator*first**2 - numerator*second**2
    factor, remainder = divmod(pole, LOWER_ORDER)
    assert not remainder and factor.degrees() == (0, 9, 18)
    verify_resultant_by_interpolation(factor, primitive_level(), (2**1458*3**9, 117, 1944))
    print("Verified the genuine origin pole in residues eleven and fifteen.", flush=True)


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
    parser.add_argument("--distance-four", action="store_true", help="check the distance-four pole resultant")
    if parser.parse_args().distance_four:
        verify_distance_four()
    else:
        verify_scalar_jumps()
