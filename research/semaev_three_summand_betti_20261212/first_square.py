"""Verify the determinant governing the first slope-one square-map defect."""

from collections import Counter, defaultdict
from functools import reduce
from math import gcd

from flint import fmpz_mpoly_ctx

from endpoint import exponent_sum, terms

RING = fmpz_mpoly_ctx.get(("b", "d"))
B, D = RING.gens()
ZERO, ONE = RING.constant(0), RING.constant(1)
QUADRICS = (
    {(0, 0, 2): -B*D, (0, 1, 1): -B},
    {(1, 0, 1): -B, (0, 0, 2): B, (0, 1, 1): D, (0, 2, 0): ONE},
    {(1, 0, 1): D, (1, 1, 0): 2*ONE, (0, 0, 2): -ONE},
    {(2, 0, 0): ONE},
)
DISCRIMINANT_FACTOR = 16*B**2 - 8*B*D**2 - 36*B*D - 27*B + D**4 + D**3
ORDER_TWELVE_FACTOR = (
    3*B**4 - B**3*(D**2 + 11*D + 10) + 10*B**2*(D + 1)**2
    + B*(D**4 - D**3 - 9*D**2 - 11*D - 4)
    + D**6 + 6*D**5 + 16*D**4 + 24*D**3 + 21*D**2 + 10*D + 2
)


def prime_to_six(number):
    remaining = abs(int(number))
    for prime in (2, 3):
        while remaining % prime == 0:
            remaining //= prime
    return remaining


def unit(polynomial):
    if len(polynomial) != 1:
        return False
    (_, d_power), coefficient = next(iter(polynomial.terms()))
    return not d_power and prime_to_six(coefficient) == 1


def multiplication_kernel_constraints(base, degree):
    # For each coordinate-product monomial, pair the preimages with a fixed one.
    preimages = defaultdict(list)
    for axis in range(3):
        variable = tuple(int(i == axis) for i in range(3))
        for term in terms(degree):
            preimages[exponent_sum(term, variable)].append((axis, term))
    columns = [
        (slot, pairs[0], pair)
        for slot in range(base + 1)
        for pairs in preimages.values()
        for pair in pairs[1:]
    ]
    rows = defaultdict(dict)
    for column, (slot, first, second) in enumerate(columns):
        for sign, (axis, term) in zip((1, -1), (first, second)):
            for i, quadric in enumerate(QUADRICS):
                row_slot = slot - i
                if not 0 <= row_slot < base - 2:
                    continue
                for exponent, coefficient in quadric.items():
                    row = rows[axis, row_slot, exponent_sum(term, exponent)]
                    row[column] = row.get(column, ZERO) + sign*coefficient
    return [{j: value for j, value in row.items() if value} for row in rows.values()], len(columns)


def remove_common_b(row):
    exponent = min(i for entry in row.values() for (i, _), _ in entry.terms())
    return {j: entry // B**exponent for j, entry in row.items()}


def reduce_by_units(rows, column_count, primitive=False):
    pivots_used = 0
    while pivots_used < column_count:
        sizes = Counter(column for row in rows for column in row)
        choices = [
            (len(row)*sizes[column], len(row), entry.degrees()[0], i, column)
            for i, row in enumerate(rows)
            for column, entry in row.items()
            if unit(entry)
        ]
        if not choices:
            break
        _, _, _, i, column = min(choices)
        pivot_row = rows.pop(i)
        pivot = pivot_row.pop(column)
        reduced_rows = []
        for row in rows:
            if column not in row:
                reduced_rows.append(row)
                continue
            coefficient = row.pop(column)
            new_row = {
                j: pivot*row.get(j, ZERO) - coefficient*pivot_row.get(j, ZERO)
                for j in set(row) | set(pivot_row)
            }
            new_row = {j: entry for j, entry in new_row.items() if entry}
            if new_row:
                new_row = remove_common_b(new_row)
                if primitive:
                    content = reduce(gcd, (int(entry.content()) for entry in new_row.values()))
                    scale = content // prime_to_six(content)
                    new_row = {j: entry // scale for j, entry in new_row.items()}
                reduced_rows.append(new_row)
        rows = reduced_rows
        pivots_used += 1
    return rows, pivots_used


def normalize(row):
    content = reduce(gcd, (abs(int(value)) for entry in row.values() for _, value in entry.terms()))
    scale = content // prime_to_six(content)
    if row[min(row)].leading_coefficient() < 0:
        scale = -scale
    return {j: entry // scale for j, entry in remove_common_b(row).items()}


def determinant(matrix):
    previous = ONE
    sign = 1
    for k in range(len(matrix) - 1):
        pivot = next(i for i in range(k, len(matrix)) if matrix[i][k])
        if pivot != k:
            matrix[pivot], matrix[k] = matrix[k], matrix[pivot]
            sign = -sign
        for i in range(k + 1, len(matrix)):
            for j in range(k + 1, len(matrix)):
                numerator = matrix[i][j]*matrix[k][k] - matrix[i][k]*matrix[k][j]
                assert not (numerator % previous)
                matrix[i][j] = numerator // previous
        previous = matrix[k][k]
    return sign * matrix[-1][-1]


def reduced_matrix():
    rows, columns = multiplication_kernel_constraints(5, 4)
    assert columns == 144
    rows, pivots_used = reduce_by_units(rows, columns)
    assert pivots_used == 133
    distinct = []
    for row in rows:
        normalized = normalize(row)
        if normalized not in distinct:
            distinct.append(normalized)
    remaining = sorted({column for row in distinct for column in row})
    assert len(remaining) == len(distinct) == 11
    return [[row.get(column, ZERO) for column in remaining] for row in distinct]


def verify():
    minor = determinant(reduced_matrix())
    assert minor == 2**11*3**4*B**12*DISCRIMINANT_FACTOR**4*ORDER_TWELVE_FACTOR

    # Complete the square at [3]R, then double in the Weierstrass equation.
    # The formulas are represented with their indicated denominators cleared.
    twice_y3 = B - D**2 - 3*D - 2
    four_a2 = D**2 - 4*B
    twice_a4 = D*B
    x3 = D + 1
    twice_slope_numerator = 6*x3**2 + four_a2*x3 + twice_a4
    x6_numerator = twice_slope_numerator**2 - (8*x3 + four_a2)*twice_y3**2
    twice_y6_numerator = twice_slope_numerator*(4*x3*twice_y3**2 - x6_numerator) - 4*twice_y3**4
    assert twice_y6_numerator == 4*(D + 1)*ORDER_TWELVE_FACTOR
    print("Verified the first square-map determinant and its sixfold ordinate factor")


if __name__ == "__main__":
    verify()
