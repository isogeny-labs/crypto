"""Check four regular scalar jumps on a marked curve of doubled order 42."""

from flint import fmpz_mod_poly_ctx, fq_default_ctx

from transport import regular_scalar_derivative


def verify():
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
    verify()
