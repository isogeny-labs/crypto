"""Verify the integer third-square determinant on two Tate parameter lines."""

from argparse import ArgumentParser
from math import gcd, prod
from flint import fmpz_mat, fmpz_poly
from scipy.optimize import linear_sum_assignment

from first_square import DISCRIMINANT_FACTOR, ORDER_TWELVE_FACTOR, RING
from order_thirty_six import order_thirty_six_factor
from second_square import order_twenty_four_factor
from third_square import residual_matrix, square_rows


def specialize(polynomial):
    terms = [(int(i), int(value)) for (i, j), value in polynomial.terms() if j == 0]
    coefficients = [0] * (1 + max((i for i, _ in terms), default=0))
    for degree, value in terms:
        coefficients[degree] = value
    return fmpz_poly(coefficients)


def specialize_b_one(polynomial):
    terms = [(int(j), int(value)) for (_, j), value in polynomial.terms()]
    coefficients = [0] * (1 + max((j for j, _ in terms), default=0))
    for degree, value in terms:
        coefficients[degree] += value
    return fmpz_poly(coefficients)


def determinant_degree_bounds(matrix):
    weights = [[entry.degree() for entry in row] for row in matrix]
    # Use a negative sentinel for zero entries when finding a full matching.
    weights = [[weight if weight >= 0 else -1000 for weight in row] for row in weights]
    _, matching = linear_sum_assignment(weights, maximize=True)
    column_bounds = [0] * len(matrix)
    for _ in matrix:
        for row, pivot in zip(weights, matching):
            for column, weight in enumerate(row):
                bound = column_bounds[pivot] + weight - row[pivot]
                column_bounds[column] = max(column_bounds[column], bound)
    row_bounds = [row[pivot] - column_bounds[pivot] for row, pivot in zip(weights, matching)]
    assert all(
        degree <= row_bounds[i] + column_bounds[j]
        for i, row in enumerate(matrix) for j, entry in enumerate(row)
        if (degree := entry.degree()) >= 0
    )
    return row_bounds, column_bounds


def determinant_degree_bound(matrix):
    rows, columns = determinant_degree_bounds(matrix)
    return sum(rows) + sum(columns)


def verify(matrix, b_one=False):
    evaluate_line = specialize_b_one if b_one else specialize
    matrix = [[evaluate_line(entry) for entry in row] for row in matrix]
    bound = determinant_degree_bound(matrix)
    assert bound == (989 if b_one else 561)
    order_thirty_six = RING.from_dict({(i, j): value for i, j, value in order_thirty_six_factor()})
    expected = (
        2**421 * 3**228 * evaluate_line(RING.gen(0))**379
        * evaluate_line(DISCRIMINANT_FACTOR)**56 * evaluate_line(ORDER_TWELVE_FACTOR)
        * evaluate_line(order_twenty_four_factor()) * evaluate_line(order_thirty_six)
    )
    assert expected.degree() == (308 if b_one else 547)
    for index in range(bound + 1):
        value = (-1)**index * ((index+1)//2)
        evaluated = [[int(entry(value)) for entry in row] for row in matrix]
        row_content = [gcd(*row) or 1 for row in evaluated]
        divided = [[entry//common for entry in row] for row, common in zip(evaluated, row_content)]
        column_content = [gcd(*column) or 1 for column in zip(*divided)]
        primitive = [[entry//common for entry, common in zip(row, column_content)] for row in divided]
        determinant = int(fmpz_mat(primitive).det())*prod(row_content)*prod(column_content)
        assert determinant == expected(value), value
    line = "b=1" if b_one else "d=0"
    print(f"Verified the integer determinant at {bound + 1} abscissae with {line}.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--b-one", action="store_true", help="verify the b=1 parameter line")
    args = parser.parse_args()
    verify(square_rows(residual_matrix()), args.b_one)
