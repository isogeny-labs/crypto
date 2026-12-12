"""Check a full-size minor of the second square map by degree-bounded evaluation."""

from argparse import ArgumentParser
from functools import reduce

from flint import fmpz_poly, nmod_poly
from sympy import isprime

from first_square import (
    B, DISCRIMINANT_FACTOR, ONE, ORDER_TWELVE_FACTOR, RING, ZERO,
    multiplication_kernel_constraints, normalize, prime_to_six, reduce_by_units,
)
from residue_one import A as TATE_B, B as TATE_D, EllipticFunction

SELECTED_ROWS = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20,
                 21, 22, 23, 25, 26, 27, 28, 29, 31, 32, 33, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44)
ROW_BOUNDS = (1, 0, 2, -2, 3, 7, 2, 1, 0, 1, -1, -2, 1, 0, 1, 6, 5, 5, 6, 1, 0,
              -3, -1, 3, 2, 5, 4, 4, 2, 4, 1, 0, 0, -1, 0, 5, 5, 6, 5, 4, 0)
COLUMN_BOUNDS = (5, 5, 5, 5, 4, 6, 4, 4, 5, 4, 0, 1, 4, 2, 0, 1, 5, 4, 4, 4, 4,
                 5, 6, 3, 4, 5, 5, 4, 5, 2, 3, 5, 6, 7, 2, 3, 6, 3, 4, 4, 5)
def tate_add(left, right):
    # The Tate equation after completing the square.
    b, d = TATE_B, TATE_D
    a2 = EllipticFunction(d*d - 4*b, 0, 4)
    a4 = EllipticFunction(d*b, 0, 2)
    x, y = left
    u, v = right
    slope = (3*x*x + 2*a2*x + a4) / (2*y) if x == u else (y - v) / (x - u)
    out_x = slope*slope - x - u - a2
    return out_x, slope*(x - out_x) - y


def order_twenty_four_factor():
    b, d = TATE_B, TATE_D
    point = EllipticFunction(0), EllipticFunction(-b, 0, 2)
    twice = tate_add(point, point)
    third = tate_add(twice, point)
    fourth = tate_add(twice, twice)
    sixth = tate_add(third, third)
    ordinate = tate_add(sixth, sixth)[1]
    factors = ordinate.even.factor()[1]
    candidates = [p for p, power in factors if p.degrees()[0] == 16 and power == 1]
    assert len(candidates) == 1
    factor = candidates[0]
    assert factor.degrees()[2] == 0
    small_factor = 2*b*b - b*d*d - 5*b*d - 4*b + (d + 1)**2
    sixfold_factor = EllipticFunction(2*(b - d*d - 3*d - 2)**3)*sixth[1] / EllipticFunction(d + 1)
    assert fourth[1] == EllipticFunction(-b*small_factor, 0, 2*(d + 1)**3)
    assert ordinate == (
        EllipticFunction(-small_factor*factor, 0, 2*(d + 1)**3*(b - d*d - 3*d - 2)**3)
        / (sixfold_factor*sixfold_factor*sixfold_factor)
    )
    return RING.from_dict({(int(i), int(j)): value for (i, j, _), value in factor.terms()})


def remove_parameter_units(row):
    common = reduce(lambda left, right: left.gcd(right), (entry for entry in row if entry), ZERO)
    assert common
    content = abs(int(common.content()))
    scale = ONE * (content // prime_to_six(content))
    for factor in (B, DISCRIMINANT_FACTOR):
        while not (common % factor):
            common //= factor
            scale *= factor
    return [entry // scale for entry in row]


def reduced_matrix():
    rows, columns = multiplication_kernel_constraints(8, 8)
    assert columns == 720
    rows, pivots = reduce_by_units(rows, columns, primitive=True)
    assert pivots == 679
    distinct = []
    for row in rows:
        normalized = normalize(row)
        if normalized not in distinct:
            distinct.append(normalized)
    remaining = sorted({column for row in distinct for column in row})
    assert len(remaining) == 41 and len(distinct) == 45
    matrix = [remove_parameter_units([row.get(column, ZERO) for column in remaining]) for row in distinct]
    matrix = list(map(list, zip(*(remove_parameter_units(column) for column in zip(*matrix)))))
    assert [2*B*entry for entry in matrix[18]] == [first - second for first, second in zip(matrix[17], matrix[16])]
    assert matrix[24] == [B*first - second for first, second in zip(matrix[22], matrix[23])]
    assert [2*B*entry for entry in matrix[30]] == [first - second for first, second in zip(matrix[29], matrix[28])]
    assert matrix[34] == [first + 2*B*second for first, second in zip(matrix[32], matrix[33])]
    return matrix


def evaluate(terms, parameter, polynomial):
    coefficients = [0] * (1 + max((int(i) for (i, _), _ in terms), default=0))
    for (i, j), coefficient in terms:
        coefficients[int(i)] += int(coefficient)*parameter**int(j)
    return polynomial(coefficients)


def determinant(matrix, one):
    previous = one
    sign = 1
    for k in range(len(matrix) - 1):
        pivot = next(i for i in range(k, len(matrix)) if matrix[i][k])
        if pivot != k:
            matrix[pivot], matrix[k] = matrix[k], matrix[pivot]
            sign = -sign
        leading = matrix[k][k]
        for i in range(k + 1, len(matrix)):
            factor = matrix[i][k]
            for j in range(k + 1, len(matrix)):
                if matrix[i][j] or factor and matrix[k][j]:
                    numerator = leading*matrix[i][j] - factor*matrix[k][j]
                    matrix[i][j], remainder = divmod(numerator, previous)
                    assert not remainder
        previous = leading
    return sign*matrix[-1][-1]


def verify(prime=None, shard=0, shards=1):
    reduced = reduced_matrix()
    matrix = [reduced[i] for i in SELECTED_ROWS]
    for row, row_bound in zip(matrix, ROW_BOUNDS):
        assert all(not entry or entry.degrees()[1] <= row_bound + column_bound
                   for entry, column_bound in zip(row, COLUMN_BOUNDS))
    degree_bound = sum(ROW_BOUNDS)+sum(COLUMN_BOUNDS)
    expected = -(2**51*3**20)*B**70*DISCRIMINANT_FACTOR**20*ORDER_TWELVE_FACTOR*order_twenty_four_factor()
    assert expected.degrees()[1] <= degree_bound
    coefficient_rows = [[list(entry.terms()) for entry in row] for row in matrix]
    expected_terms = list(expected.terms())
    if prime is not None:
        assert prime > degree_bound and isprime(prime)
        polynomial = lambda values: nmod_poly(values, prime)
        start = 0
    else:
        polynomial = fmpz_poly
        start = -(degree_bound + 1)//2
    for parameter in range(start + shard, start + degree_bound + 1, shards):
        specialization = [[evaluate(terms, parameter, polynomial) for terms in row] for row in coefficient_rows]
        assert determinant(specialization, polynomial([1])) == evaluate(expected_terms, parameter, polynomial), parameter
    print(f"Verified second-square minor in characteristic {prime or 0}, shard {shard + 1}/{shards}")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--prime", type=int, default=65537)
    parser.add_argument("--exact", action="store_true")
    parser.add_argument("--shard", type=int, default=0)
    parser.add_argument("--shards", type=int, default=1)
    args = parser.parse_args()
    assert 0 <= args.shard < args.shards
    verify(None if args.exact else args.prime, args.shard, args.shards)
