"""Verify the integer third-square determinant on the Tate line d=0."""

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


def verify(matrix):
    matrix = [[specialize(entry) for entry in row] for row in matrix]
    bound = determinant_degree_bound(matrix)
    assert bound == 561
    order_thirty_six = RING.from_dict({(i, j): value for i, j, value in order_thirty_six_factor()})
    expected = (
        2**421 * 3**228 * fmpz_poly([0, 1])**379
        * specialize(DISCRIMINANT_FACTOR)**56 * specialize(ORDER_TWELVE_FACTOR)
        * specialize(order_twenty_four_factor()) * specialize(order_thirty_six)
    )
    assert expected.degree() == 547
    start = -(bound // 2)
    for b in range(start, start + bound + 1):
        evaluated = fmpz_mat([[entry(b) for entry in row] for row in matrix])
        assert evaluated.det() == expected(b), b
    print(f"Verified the integer determinant at {bound + 1} abscissae with d=0.")


if __name__ == "__main__":
    verify(square_rows(residual_matrix()))
