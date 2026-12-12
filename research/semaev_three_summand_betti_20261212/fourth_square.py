"""Verify the square presentation of the fourth multiplication defect."""

from math import gcd

from flint import fmpz_mat

from first_square import B, ONE, ZERO, multiplication_kernel_constraints, normalize, reduce_by_units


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


if __name__ == "__main__":
    verify_generic_rank(square_rows(residual_matrix()))
    print("Verified the fourth square presentation and generic rank in every admissible characteristic.")
