"""Certify simple regular rank jumps at doubled order twenty-four."""

from argparse import ArgumentParser

from flint import fmpz_mod_poly_ctx, fmpz_mpoly_ctx, fq_default_ctx, nmod_poly
from sympy import Poly, cancel, isprime, symbols

from fourth_square import primitive_level
from residue_one import A as TATE_B, EllipticFunction
from second_square import tate_add
from third_square import admissible_points, residual_matrix, sparse_evaluator, square_rows
from transport import curve_add, regular_scalar_derivative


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


def order_forty_eight_factor():
    point = EllipticFunction(0), EllipticFunction(-TATE_B, 0, 2)
    twice = tate_add(point, point)
    fourth = tate_add(twice, twice)
    eighth = tate_add(fourth, fourth)
    third = tate_add(twice, point)
    sixth = tate_add(third, third)
    twelfth = tate_add(sixth, sixth)
    ordinate = tate_add(twelfth, twelfth)[1]
    content, factors = ordinate.even.factor()
    assert abs(int(content)) == 1
    by_degree = {int(factor.degrees()[0]): factor for factor, power in factors if power == 1}
    assert set(by_degree) == {8, 64}
    factor16, factor48 = by_degree[8], by_degree[64]
    assert factor16.degrees() == (8, 12, 0) and not (eighth[1].even % factor16)
    assert factor48.degrees() == (64, 96, 0)
    return [(int(i), int(j), int(value)) for (i, j, _), value in factor48.terms()]


def has_order_forty_eight(b, d, field):
    # Complete the square and translate to short Weierstrass form.
    b, d = field(b), field(d)
    a2, a4 = d*d/4-b, d*b/2
    a = a4-a2*a2/3
    point = a2/3, -b/2
    twice = curve_add(point, point, a)
    third = curve_add(twice, point, a)
    sixth = curve_add(third, third, a)
    twelfth = curve_add(sixth, sixth, a)
    twenty_fourth = curve_add(twelfth, twelfth, a)
    fourth = curve_add(twice, twice, a)
    eighth = curve_add(fourth, fourth, a)
    return (twenty_fourth is not None and twenty_fourth[1] == field(0)
            and curve_add(eighth, eighth, a) is not None)


def sweep_third_defect(primes):
    if any(prime <= 3 or not isprime(prime) for prime in primes):
        raise ValueError("the sweep requires primes greater than three")
    matrix = square_rows(residual_matrix())
    rows = [[[(tuple(map(int, e)), int(c)) for e, c in entry.terms()] for entry in row] for row in matrix]
    factor = order_forty_eight_factor()
    for prime in primes:
        field = fq_default_ctx(prime, 1)
        evaluate = sparse_evaluator(rows, prime)
        count = 0
        for b, d in admissible_points(factor, prime, first_d=0):
            assert has_order_forty_eight(b, d, field)
            assert evaluate(b, d).det() != 0, (prime, b, d)
            count += 1
        print(f"Checked {count} rational order-48 targets in characteristic {prime}.", flush=True)


def verify_rank_jumps():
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


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--third-sweep", nargs="+", type=int, metavar="PRIME")
    args = parser.parse_args()
    if args.third_sweep is None:
        verify_rank_jumps()
    else:
        sweep_third_defect(args.third_sweep)
