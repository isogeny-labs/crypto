"""Certify simple regular rank jumps at doubled order twenty-four."""

from flint import fmpz_mod_poly_ctx, fmpz_mpoly_ctx, fq_default_ctx, nmod_poly
from sympy import Poly, cancel, symbols

from fourth_square import primitive_level
from transport import regular_scalar_derivative


def verify_outer_pole_obstruction():
    a, b = symbols("a b")
    g = 1+a+b
    x2 = cancel((3+2*a+b)**2/(4*g)-a-2)
    x3 = cancel(g*((3+2*a+b)*(1-x2)/(2*g)-2)**2/(x2-1)**2-a-x2-1)
    x9 = cancel(b/x3)
    x6 = cancel((x3*x3-b)**2/(4*x3*(x3*x3+a*x3+b)))
    pole = cancel(x9*(1-x9)**2*(x2-b)**2 - (x2-1)**2*(b-x9)**2)
    torsion = cancel(x6*x6-b)

    ring = fmpz_mpoly_ctx.get(("a", "b"))
    numerators = [
        ring.from_dict({key: int(value) for key, value in Poly(f.as_numer_denom()[0], a, b).terms()})
        for f in (pole, torsion)
    ]
    _, parameter = ring.gens()
    assert numerators[0].resultant(numerators[1], 0) == 2**216 * parameter**30 * (parameter-1)**324
    print("Verified the unit resultant for the residue-four pole coefficient.")


if __name__ == "__main__":
    field = fq_default_ctx(modulus=fmpz_mod_poly_ctx(37)([2, 33, 1]), var="z")
    target = field(4), field(17)
    point = field([8, 33]), field([31, 4])
    for residue in (4, 5):
        derivative = regular_scalar_derivative(field, (1, 36), target, point, 24, residue)
        assert any(entry != field(0) for row in derivative for entry in row)
    print("Verified simple regular rank jumps in residues four and five at doubled order twenty-four.")

    prime = 65537
    b = nmod_poly([0, 1], prime)
    f12, f24, f36, f48 = (
        nmod_poly([int(c) % prime for c in primitive_level(order).coeffs()], prime)
        for order in (12, 24, 36, 48)
    )
    assert f48.degree() == 64 and f48.gcd(b*(16*b-27)*f12*f24*f36).degree() == 0
    print("Verified that the order-forty-eight roots on the Tate line avoid the third defect.")
    verify_outer_pole_obstruction()
