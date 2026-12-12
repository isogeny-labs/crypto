"""Verify the simple regular rank jumps at doubled order thirty."""

from flint import fmpz_mod_poly_ctx, fmpz_mpoly_ctx, fq_default_ctx

from transport import regular_scalar_derivative


def verify_outer_pole_obstruction():
    ring = fmpz_mpoly_ctx.get(("a", "b"))
    a, b = ring.gens()
    g = 1+a+b
    n2, d2 = (1-b)**2, 4*g
    n4 = (n2*n2-b*d2*d2)**2
    d4 = 4*n2*(n2*n2+a*n2*d2+b*d2*d2)*d2
    u = n4*d2-n2*d4
    n13, d13 = (n4*n4-b*d4*d4)*(b*d2-n2), b*(n4-d4)*u
    n14, d14 = (n2*n4-b*d2*d4)*(b-1), b*(n2-d2)*(n4-d4)
    rank_numerator = b*d4*(d13*d14-n13*d14-n14*d13)**2 - n4*(d13-n13)**2*d14**2
    pole = rank_numerator//rank_numerator.gcd(n4*d13**2*d14**2)

    psi3 = 3+4*a+6*b-b*b
    psi4_part = 1+2*a+5*b-5*b*b-2*a*b*b-b**3
    psi5 = 32*g*g*psi4_part-psi3**3
    n5, d5 = psi5**2-8*g*psi4_part*psi3*(psi5-4*psi4_part**2), psi5**2
    order_numerator = n5**4-6*b*n5*n5*d5*d5-4*a*b*n5*d5**3-3*b*b*d5**4
    order_condition = order_numerator//order_numerator.gcd(d5**4)
    low_order = 4*a*b+3*b*b+6*b-1
    assert not (pole % low_order) and not (order_condition % low_order)
    content, factors = (pole//low_order).factor()
    primitive_order = order_condition//low_order
    assert abs(int(content)) == 1 and abs(int(primitive_order.content())) == 1
    assert primitive_order.degrees() == (24, 48)
    assert sorted((factor.degrees(), power) for factor, power in factors) == [
        ((0, 1), 4), ((4, 8), 2), ((9, 18), 1),
    ]
    for factor, _ in factors:
        if factor.degrees()[0] == 0:
            assert factor == b-1
        else:
            if factor.degrees()[0] == 4:
                expected = 2**192*b**15*(b-1)**256
            else:
                expected = 2**432*b**34*(b-1)**576
            assert factor.resultant(primitive_order, 0) in (expected, -expected)
    print("Verified the unit resultants for the outer order-thirty pole coefficient.")


if __name__ == "__main__":
    modulus = fmpz_mod_poly_ctx(53)([5, 0, 1] + [0]*27 + [1])
    field = fq_default_ctx(modulus=modulus, var="z")
    x = field([1, 12, 45, 40, 1, 14, 17, 20, 5, 47, 1, 19, 47, 33, 14,
               20, 1, 9, 0, 13, 0, 43, 50, 39, 22, 40, 19, 25, 38, 36])
    y = field([0, 39, 31, 48, 32, 45, 16, 15, 21, 19, 13, 52, 4, 7, 21,
               0, 25, 7, 10, 46, 6, 6, 10, 48, 10, 43, 19, 22, 31, 26])
    for residue in (5, 6, 7):
        derivative = regular_scalar_derivative(field, (1, 7), (field(0), field(22)),
                                               (x, y), 30, residue)
        assert any(value != field(0) for row in derivative for value in row)
    print("Verified the three distinct simple regular rank jumps at doubled order thirty.")
    verify_outer_pole_obstruction()
