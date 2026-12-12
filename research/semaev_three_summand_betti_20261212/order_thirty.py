"""Verify the simple regular rank jumps at doubled order thirty."""

from flint import fmpz_mod_poly_ctx, fq_default_ctx

from transport import regular_scalar_derivative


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
