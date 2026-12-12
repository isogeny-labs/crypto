"""Verify the third-square determinant on Tate lines or a modular grid."""

from argparse import ArgumentParser
from math import gcd, prod
from flint import fmpz_mat, fmpz_poly
from scipy.optimize import linear_sum_assignment

from first_square import DISCRIMINANT_FACTOR, ORDER_TWELVE_FACTOR, RING
from order_thirty_six import order_thirty_six_factor
from second_square import order_twenty_four_factor
from third_square import residual_matrix, sparse_evaluator, square_rows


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


def determinant_degree_bounds(matrix, degree=fmpz_poly.degree):
    weights = [[degree(entry) for entry in row] for row in matrix]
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
        for i, row in enumerate(weights) for j, degree in enumerate(row)
        if degree >= 0
    )
    return row_bounds, column_bounds


def determinant_degree_bound(matrix, degree=fmpz_poly.degree):
    rows, columns = determinant_degree_bounds(matrix, degree)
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


def verify_modular_grid(matrix, shard, shards):
    prime = 65537

    def weighted_degree(polynomial, b_weight, d_weight):
        return max((b_weight*i + d_weight*j for (i, j), _ in polynomial.terms()), default=-1)

    weights = ((1, 0), (0, 1), (2, 1))
    bounds = tuple(determinant_degree_bound(matrix, lambda entry: weighted_degree(entry, *w)) for w in weights)
    assert bounds == (565, 989, 1220)
    b_bound, d_bound, total_bound = bounds
    order_thirty_six = RING.from_dict({(i, j): value for i, j, value in order_thirty_six_factor()})
    factors = (DISCRIMINANT_FACTOR, ORDER_TWELVE_FACTOR, order_twenty_four_factor(), order_thirty_six)
    for (b_weight, d_weight), bound in zip(weights, bounds):
        degree = (379*b_weight + 56*weighted_degree(factors[0], b_weight, d_weight)
                  + sum(weighted_degree(factor, b_weight, d_weight) for factor in factors[1:]))
        assert degree <= bound
    matrix_terms = [
        [[((int(i), int(j)), int(value)) for (i, j), value in entry.terms()] for entry in row]
        for row in matrix
    ]
    evaluate = sparse_evaluator(matrix_terms, prime)
    factor_terms = [[(int(i), int(j), int(value) % prime) for (i, j), value in factor.terms()]
                    for factor in factors]
    d_degree = max(j for terms in factor_terms for i, j, value in terms)
    scale = pow(2, 421, prime)*pow(3, 228, prime) % prime
    count = 0
    # After proving equality on d=0,...,k-1, their product of linear factors
    # divides the difference. Its residual b-degree at d=k is the row bound.
    for d in range(shard, d_bound + 1, shards):
        d_powers = [pow(d, j, prime) for j in range(d_degree + 1)]
        coefficients = []
        for terms in factor_terms:
            specialized = [0]*(1 + max(i for i, j, value in terms))
            for i, j, value in terms:
                specialized[i] = (specialized[i] + value*d_powers[j]) % prime
            coefficients.append(specialized)
        for b in range(min(b_bound, (total_bound - d)//2) + 1):
            values = []
            for specialized in coefficients:
                value = 0
                for coefficient in reversed(specialized):
                    value = (value*b + coefficient) % prime
                values.append(value)
            expected = scale * pow(b, 379, prime) * pow(values[0], 56, prime) * prod(values[1:]) % prime
            assert int(evaluate(b, d).det()) == expected, (b, d)
            count += 1
    print(f"Verified {count} points in modular grid shard {shard} of {shards}.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--b-one", action="store_true", help="verify the b=1 parameter line")
    modes.add_argument("--modular-grid", action="store_true", help="verify the full identity modulo 65537")
    parser.add_argument("--shard", type=int, default=0)
    parser.add_argument("--shards", type=int, default=1)
    args = parser.parse_args()
    if not 0 <= args.shard < args.shards:
        parser.error("require 0 <= shard < shards")
    matrix = square_rows(residual_matrix())
    if args.modular_grid:
        verify_modular_grid(matrix, args.shard, args.shards)
    else:
        verify(matrix, args.b_one)
