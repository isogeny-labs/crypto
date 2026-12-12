"""Verify the square presentation of the fourth multiplication defect."""

from argparse import ArgumentParser
from functools import cache
from math import gcd

from flint import fmpz_mat, fmpz_poly, nmod_poly

from first_square import B, ONE, ZERO, multiplication_kernel_constraints, normalize, reduce_by_units
from third_determinant import determinant_degree_bound, specialize
from third_square import sparse_evaluator


def residual_matrix():
    rows, columns = multiplication_kernel_constraints(14, 16)
    assert columns == 4320
    rows, pivots = reduce_by_units(rows, columns, primitive=True)
    assert pivots == 4098
    distinct = []
    for row in rows:
        normalized = normalize(row)
        if normalized not in distinct:
            distinct.append(normalized)
    remaining = sorted({column for row in distinct for column in row})
    assert len(distinct) == 242 and len(remaining) == 222
    return [[row.get(column, ZERO) for column in remaining] for row in distinct]


def square_rows(matrix):
    # Every omitted row is an integer polynomial combination of two retained rows.
    relations = (
        (47, 48, 432*B**2, 50, ONE),
        (49, 51, -ONE, 52, 432*B**2),
        (54, 55, 432*B, 56, -ONE),
        (93, 94, 1296*B**4, 96, ONE),
        (122, 123, -B**3, 124, 108*ONE),
        (132, 133, 81*ONE, 135, B**3),
        (134, 136, -B**3, 137, 81*ONE),
        (145, 146, -64*B**2, 147, ONE),
        (155, 156, ONE, 157, 324*ONE),
        (171, 172, -ONE, 173, 54*ONE),
        (175, 176, B**3, 177, 162*ONE),
        (178, 179, B, 180, 108*ONE),
        (191, 192, -ONE, 193, 108*ONE),
        (194, 195, -ONE, 196, 108*ONE),
        (201, 202, B**2, 203, 216*ONE),
        (204, 205, -ONE, 206, 108*ONE),
        (211, 212, -B**2, 213, 108*ONE),
        (214, 215, -B**2, 216, 216*ONE),
        (217, 218, -ONE, 219, 108*ONE),
        (228, 229, -B**2, 230, 108*ONE),
    )
    omitted = {relation[0] for relation in relations}
    for row, first, left, second, right in relations:
        assert first not in omitted and second not in omitted
        assert matrix[row] == [left*a + right*b for a, b in zip(matrix[first], matrix[second])]
    result = [row for i, row in enumerate(matrix) if i not in omitted]
    assert len(result) == len(result[0]) == 222
    return result


def verify_generic_rank(matrix):
    # Their determinant gcd excludes bad characteristics outside two and three.
    determinants = [
        int(fmpz_mat([[entry(1, d) for entry in row] for row in matrix]).det())
        for d in (0, 1, 2)
    ]
    assert gcd(*determinants) == 2**2106 * 3**879


@cache
def division_value(index):
    """Generalized Weierstrass division polynomial at the marked Tate point on d=0."""
    b = fmpz_poly([0, 1])
    if index <= 4:
        return (fmpz_poly([0]), fmpz_poly([1]), -b, -b**3, b**5)[index]
    half = index // 2
    if index % 2:
        return (division_value(half+2)*division_value(half)**3
                - division_value(half-1)*division_value(half+1)**3)
    dividend = division_value(half)*(division_value(half+2)*division_value(half-1)**2
                                    - division_value(half-2)*division_value(half+1)**2)
    quotient, remainder = divmod(dividend, division_value(2))
    assert not remainder
    return quotient


def primitive_level(index):
    numerator = division_value(index)*division_value(index//6)
    denominator = division_value(index//2)*division_value(index//3)
    quotient, remainder = divmod(numerator, denominator)
    assert quotient and not remainder
    valuation = next(i for i, coefficient in enumerate(quotient.coeffs()) if coefficient)
    return fmpz_poly(quotient.coeffs()[valuation:])


def verify_tate_line(matrix):
    prime = 65537
    specialized = [[specialize(entry) for entry in row] for row in matrix]
    bound = determinant_degree_bound(specialized)
    assert bound == 2034 < prime
    rows = [[[((i, 0), int(c)) for i, c in enumerate(entry.coeffs()) if c]
             for entry in row] for row in specialized]
    evaluate = sparse_evaluator(rows, prime)

    b = nmod_poly([0, 1], prime)
    levels = nmod_poly([1], prime)
    for order in (12, 24, 36, 48):
        levels *= nmod_poly([int(c) % prime for c in primitive_level(order).coeffs()], prime)
    assert levels.gcd(levels.derivative()).degree() == 0
    expected = (2**2106 * 3**879 % prime) * b**1697 * (16*b-27)**120 * levels
    assert expected.degree() == 1937
    for value in range(bound+1):
        assert evaluate(value, 0).det() == expected(value), value
    print("Verified the fourth determinant factorization on d=0 in characteristic 65537.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--tate-line", action="store_true", help="factor the d=0 determinant modulo 65537")
    args = parser.parse_args()
    matrix = square_rows(residual_matrix())
    if args.tate_line:
        verify_tate_line(matrix)
    else:
        verify_generic_rank(matrix)
        print("Verified the fourth square presentation and generic rank in every admissible characteristic.")
