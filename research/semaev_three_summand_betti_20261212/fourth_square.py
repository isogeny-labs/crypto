"""Verify the square presentation of the fourth multiplication defect."""

from argparse import ArgumentParser
from array import array
from contextlib import closing
from functools import cache
from hashlib import sha256
from itertools import product
from math import gcd, lcm, prod
from pathlib import Path
from sqlite3 import connect
from subprocess import run

from flint import fmpz_mat, fmpz_poly, nmod_mat, nmod_poly
from sympy import isprime

import first_square
import second_square
import third_square
from first_square import (
    B, D, DISCRIMINANT_FACTOR, ONE, RING, ZERO,
    multiplication_kernel_constraints, normalize, reduce_by_units,
)
from third_determinant import (
    crt_primes, determinant_degree_bound, determinant_degree_bounds,
    determinant_difference_bound, specialize, weighted_degree,
)
from third_square import sparse_evaluator

DETERMINANT_BOUNDS = (2078, 3026, 4701, 6693)
PROVED_BOUNDARY = (1448, 13)
EXPECTED_BOUNDARY = (1577, 120)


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


def division_step(index, value, b):
    half = index // 2
    if index % 2:
        return value(half+2)*value(half)**3 - value(half-1)*value(half+1)**3
    dividend = value(half)*(value(half+2)*value(half-1)**2 - value(half-2)*value(half+1)**2)
    quotient, remainder = divmod(dividend, -b)
    assert not remainder
    return quotient


@cache
def division_value(index):
    """Generalized Weierstrass division polynomial at the marked Tate point on d=0."""
    b = fmpz_poly([0, 1])
    if index <= 4:
        return (fmpz_poly([0]), fmpz_poly([1]), -b, -b**3, b**5)[index]
    return division_step(index, division_value, b)


@cache
def bivariate_division_value(index):
    if index <= 4:
        return (ZERO, ONE, -B, -B**3, B**5*(D+1))[index]
    return division_step(index, bivariate_division_value, B)


def primitive_level(index):
    numerator = division_value(index)*division_value(index//6)
    denominator = division_value(index//2)*division_value(index//3)
    quotient, remainder = divmod(numerator, denominator)
    assert quotient and not remainder
    valuation = next(i for i, coefficient in enumerate(quotient.coeffs()) if coefficient)
    return fmpz_poly(quotient.coeffs()[valuation:])


def bivariate_level(index):
    value = bivariate_division_value
    numerator = value(index)*value(index//6)
    denominator = value(index//2)*value(index//3)*B**(2*index**2//9)
    quotient, remainder = divmod(numerator, denominator)
    assert not remainder and specialize(quotient) == primitive_level(index)
    return quotient


def verify_level_factors():
    orders = (12, 24, 36, 48)
    levels = [bivariate_level(order) for order in orders]
    prime = 65537
    line_product = nmod_poly([1], prime)
    b = nmod_poly([0, 1], prime)
    for order, level, (b_degree, d_degree), leading in zip(
        orders, levels, ((4, 6), (16, 24), (36, 54), (64, 96)), (-3, 1, -3, 1)
    ):
        assert level.degrees() == (b_degree, d_degree)
        assert level.content() == 1
        assert (level-leading*B**b_degree).degrees()[0] < b_degree
        assert weighted_degree(level, 2, 1) == 2*b_degree
        specialization = nmod_poly(list(map(int, primitive_level(order).coeffs())), prime)
        assert specialization.degree() == b_degree
        line_product *= specialization
    assert line_product.gcd(line_product.derivative()).degree() == 0
    assert line_product.gcd(b*(16*b-27)).degree() == 0
    at_boundary = [int(level(0, 3)) % prime for level in levels]
    assert all(at_boundary[:-1]) and at_boundary[-1] == 0
    assert levels[-1].derivative(0)(0, 3) % prime != 0
    print("Verified the four primitive level factors and their squarefree line specialization.", flush=True)
    return levels


def quotient_bounds(b_removed, d_removed, weight_removed):
    degree_b, degree_d, weight, extra_weight = DETERMINANT_BOUNDS
    return (degree_b-b_removed, degree_d-d_removed, weight-weight_removed,
            extra_weight-3*b_removed)


def quotient_slice_size(bounds, index):
    degree_b, degree_d, weight, extra_weight = bounds
    if index > degree_d:
        return 0
    return max(0, min(degree_b, (weight-index)//2, (extra_weight-index)//3)+1)


def proved_quotient_bounds():
    parameter, discriminant = PROVED_BOUNDARY
    removed_b = parameter+2*discriminant+120
    return quotient_bounds(removed_b, 4*discriminant+180, 2*removed_b)


def remaining_boundary_degree():
    parameter, discriminant = EXPECTED_BOUNDARY
    proved_parameter, proved_discriminant = PROVED_BOUNDARY
    return parameter-proved_parameter+2*(discriminant-proved_discriminant)


def estimate_bivariate_replay(matrix):
    scales = (2106, 879)
    b_order = 1577
    factors = [(B, b_order), (DISCRIMINANT_FACTOR, 120)]
    factors += [(level, 1) for level in verify_level_factors()]
    weights = ((1, 0), (0, 1), (2, 1), (3, 1))
    matrix_bounds = tuple(determinant_degree_bound(
        matrix, lambda entry: weighted_degree(entry, *weight)) for weight in weights)
    product_degrees = tuple(sum(power*weighted_degree(factor, *weight) for factor, power in factors)
                            for weight in weights)
    assert matrix_bounds == DETERMINANT_BOUNDS
    assert product_degrees == (1937, 660, 3874, 5811)
    print(f"Determinant degree bounds {matrix_bounds} and candidate product degrees {product_degrees}.")
    bound, content = determinant_difference_bound(matrix, scales, factors)
    assert content == (1422, 674) and bound.bit_length() == 6152
    primes = list(crt_primes(bound))
    def grid_size(b_removed, d_removed, weight_removed):
        bounds = quotient_bounds(b_removed, d_removed, weight_removed)
        return sum(quotient_slice_size(bounds, d) for d in range(bounds[1]+1))

    short_grid = grid_size(b_order, 0, 2*b_order)
    level_grid = grid_size(b_order+120, 180, 2*b_order+240)
    nodal_grid = grid_size(b_order+240, 480, 2*b_order+480)
    full_grid = grid_size(b_order+360, 660, 2*b_order+720)
    bounds = proved_quotient_bounds()
    slice_sizes = [quotient_slice_size(bounds, d) for d in range(bounds[1]+1)]
    proved_grid = sum(slice_sizes)
    local_grid = sum(max(0, count-remaining_boundary_degree()) for count in slice_sizes)
    assert len(primes) == 101 and (short_grid, level_grid, nodal_grid, full_grid) == (
        521853, 350373, 207693, 93813)
    assert proved_grid == 495809
    assert local_grid == full_grid
    print(f"After removing 2^{content[0]} * 3^{content[1]}, the coefficient bound needs {len(primes)} primes.")
    print(f"After certifying b^{b_order}, each prime needs {matrix_bounds[1]+1} valuations "
          f"and {short_grid} evaluations.")
    print(f"Removing the four proved level factors leaves {level_grid} evaluations per prime.")
    print(f"Also certifying the discriminant power would leave {nodal_grid} evaluations per prime.")
    print(f"Removing both the level factors and the discriminant power leaves {full_grid} evaluations per prime.")
    print(f"Removing the proved boundary and level factors leaves {proved_grid} evaluations per prime.")
    print(f"Certifying both remaining boundary orders on each slice leaves {local_grid} evaluations per prime.")


def local_determinant_valuation(matrix, prime, b_value, d_value):
    """Use constant row operations and divide rows by their powers of the local parameter."""
    size = len(matrix)
    max_b, max_d = (max(entry.degrees()[variable] for row in matrix for entry in row)
                   for variable in (0, 1))
    d_powers = [pow(d_value, degree, prime) for degree in range(max_d+1)]
    shift = nmod_poly([b_value, 1], prime)
    coefficients = [[[0]*size for _ in matrix] for _ in range(max_b+1)]
    for row_number, row in enumerate(matrix):
        for column, entry in enumerate(row):
            specialized = [0]*(max_b+1)
            for (i, j), coefficient in entry.terms():
                specialized[i] = (specialized[i] + int(coefficient)*d_powers[j]) % prime
            shifted = nmod_poly(specialized, prime).compose(shift)
            for k, coefficient in enumerate(shifted.coeffs()):
                coefficients[k][row_number][column] = int(coefficient)

    valuation = 0
    nullities = []
    while True:
        for row in range(size):
            order = next((k for k, layer in enumerate(coefficients) if any(layer[row])), None)
            if order is None:
                raise ArithmeticError("The specialized determinant is identically zero")
            valuation += order
            for k in range(len(coefficients)-order):
                coefficients[k][row] = coefficients[k+order][row]
            for k in range(len(coefficients)-order, len(coefficients)):
                coefficients[k][row] = [0]*size
        while not any(map(any, coefficients[-1])):
            coefficients.pop()

        kernel, nullity = nmod_mat(coefficients[0], prime).transpose().nullspace()
        nullities.append(nullity)
        if not nullity:
            return valuation, nullities

        basis = [[int(kernel[row, i]) for row in range(size)] for i in range(nullity)]
        # An isolated coordinate in each relation gives a diagonal, invertible
        # minor, so replacing these rows is an invertible constant operation.
        replaced_rows = [
            next(row for row, value in enumerate(relation)
                 if value and all(not other[row] for other in basis if other is not relation))
            for relation in basis
        ]
        transform = nmod_mat(basis, prime)
        for layer in coefficients:
            replacements = (transform*nmod_mat(layer, prime)).tolist()
            for row, replacement in zip(replaced_rows, replacements):
                layer[row] = list(map(int, replacement))
        assert all(not any(coefficients[0][row]) for row in replaced_rows)


def strip_parameter_power(matrix):
    orders = [[min((int(i) for (i, _), _ in entry.terms()), default=None)
               for entry in row] for row in matrix]
    cap = max(order for row in orders for order in row if order is not None)
    row_weights, column_weights = determinant_degree_bounds(
        orders, lambda order: cap-order if order is not None else -1)
    row_orders = [cap-weight for weight in row_weights]
    column_orders = [-weight for weight in column_weights]
    shifted = []
    for row, row_order in zip(matrix, row_orders):
        shifted_row = []
        for entry, column_order in zip(row, column_orders):
            order = row_order+column_order
            terms = {(int(i)-order, int(j)): int(value) for (i, j), value in entry.terms()}
            assert all(i >= 0 for i, _ in terms)
            shifted_row.append(RING.from_dict(terms))
        shifted.append(shifted_row)
    exponent = sum(row_orders)+sum(column_orders)
    assert exponent == 729
    assert max(entry.degrees()[0] for row in shifted for entry in row) == 17
    return shifted, exponent


def strip_parameter_relations(matrix, relation_degree, *, sparse_only=False, limit=None):
    """Extract parameter powers using relations among the rows at b=0."""
    original = matrix.copy()
    terms = [{(j, int(d)): int(value) for j, entry in enumerate(row)
              for (i, d), value in entry.terms() if i == 0} for row in original]
    size = len(matrix)
    shifts = range(relation_degree+1)
    coordinates = sorted({(j, d+shift) for row in terms for j, d in row for shift in shifts})
    constant_rows = [[row.get((j, d-shift), 0) for j, d in coordinates]
                     for shift in shifts for row in terms]
    nonzero_columns = [tuple(j for j, value in enumerate(row) if value) for row in constant_rows]
    prime = 65537

    def modular_pivots(rows):
        reduced, rank = nmod_mat([[value % prime for value in row] for row in rows], prime).rref()
        pivots = [next(j for j in range(reduced.ncols()) if reduced[i, j]) for i in range(rank)]
        return reduced, pivots

    def solve(pivots, free_rows):
        active_columns = sorted({j for i in pivots for j in nonzero_columns[i]})
        _, reduced_columns = modular_pivots([[constant_rows[i][j] for j in active_columns] for i in pivots])
        columns = [active_columns[j] for j in reduced_columns]
        pivot_matrix = fmpz_mat([[constant_rows[i][j] for i in pivots] for j in columns])
        right = fmpz_mat([[constant_rows[i][j] for i in free_rows] for j in columns])
        return pivot_matrix.solve(right)

    reduced, pivots = modular_pivots(zip(*constant_rows))
    if len(pivots) == len(constant_rows):
        return matrix, 0
    # Keep the first dependent multiple of any row. Coefficients of equal
    # degree can occur only at earlier rows, giving a triangular leading part.
    dependent = {}
    for index in sorted(set(range(len(constant_rows))) - set(pivots)):
        dependent.setdefault(index % size, index)
    free_rows = list(dependent.values())
    solution = solve(pivots, free_rows) if relation_degree < 5 and pivots else None
    sparse_supports = [[pivot for i, pivot in enumerate(pivots) if reduced[i, free_index]]
                       for free_index in free_rows] if solution is None else []
    batch_support = []
    if sparse_only and len(sparse_supports) > 1:
        support_union = sorted(set().union(*sparse_supports))
        largest_support = max(map(len, sparse_supports))
        # Reuse the exact pivot solve when the candidate supports nearly coincide.
        if support_union and 10*len(support_union) <= 11*largest_support:
            batch_support = support_union
            solution = solve(batch_support, free_rows)
    powers = []

    def combine(free_index, support, relation):
        shift, row = divmod(free_index, size)
        denominator = lcm(*(int(coefficient.denominator) for coefficient in relation))
        weights = {row: denominator*D**shift}
        for pivot, coefficient in zip(support, relation):
            if coefficient:
                assert pivot < free_index
                pivot_shift, pivot_row = divmod(pivot, size)
                scale = int(coefficient.numerator)*(denominator//int(coefficient.denominator))
                weights[pivot_row] = weights.get(pivot_row, ZERO)-scale*D**pivot_shift
        combined = [ZERO]*size
        for row, weight in weights.items():
            if weight:
                for j, entry in enumerate(original[row]):
                    if entry:
                        combined[j] = combined[j]+weight*entry
        return combined

    def valuation(combined):
        return min(int(i) for entry in combined for (i, _), _ in entry.terms())

    for k, free_index in enumerate(free_rows):
        if solution is not None:
            support = batch_support or pivots
            relation = [solution[i, k] for i in range(len(support))]
            if batch_support and any(pivot >= free_index and value
                                     for pivot, value in zip(support, relation)):
                continue
            combined = combine(free_index, support, relation)
        else:
            # The modular support selects a smaller exact solve. Combining the
            # full rows also checks coefficients outside its pivot columns.
            support = sparse_supports[k]
            thin = solve(support, [free_index]) if support else None
            combined = combine(free_index, support, [thin[i, 0] for i in range(len(support))])
            if valuation(combined) == 0:
                if sparse_only:
                    continue
                full = solve(pivots, [free_index])
                combined = combine(free_index, pivots, [full[i, 0] for i in range(len(pivots))])
        power = valuation(combined)
        if batch_support and not power:
            continue
        assert power > 0
        powers.append(power)
        content = gcd(*(int(entry.content()) for entry in combined))
        matrix[free_index % size] = [entry//(content*B**power) if entry else ZERO for entry in combined]
        if len(powers) == limit:
            break
    return matrix, sum(powers)


def verify_parameter_bound(matrix, relation_degree=0, *, sparse_only=False):
    shifted, exponent = strip_parameter_power(matrix)
    print(f"Row and column powers give b^{exponent}.", flush=True)
    for degree in range(relation_degree+1):
        while True:
            shifted, row_power = strip_parameter_relations(shifted, degree, sparse_only=sparse_only)
            transposed, column_power = strip_parameter_relations(
                list(map(list, zip(*shifted))), degree, sparse_only=sparse_only)
            if not (row_power or column_power):
                break
            exponent += row_power+column_power
            shifted = list(map(list, zip(*transposed)))
            print(f"Relations of degree at most {degree} give b^{exponent}.", flush=True)
    print(f"Verified that b^{exponent} divides the fourth determinant over the integers.")


def verify_local_controls(matrix):
    prime = 2**61-1
    d_value = 2
    nodal_roots = (8, 3*pow(16, -1, prime) % prime)
    shifted, extracted = strip_parameter_power(matrix)
    valuation, _ = local_determinant_valuation(shifted, prime, 0, d_value)
    assert valuation == 848 and extracted+valuation == 1577
    print(f"Verified valuation {extracted+valuation} at b=0, d={d_value} modulo {prime}.", flush=True)
    boundary_prime = 65537
    for parameter, expected in ((1, 1577), (3, 1578)):
        order, _ = local_determinant_valuation(shifted, boundary_prime, 0, parameter)
        assert extracted+order == expected
        print(f"Verified valuation {expected} at b=0, d={parameter} modulo {boundary_prime}.", flush=True)
    for b_value in nodal_roots:
        valuation, nullities = local_determinant_valuation(matrix, prime, b_value, d_value)
        assert DISCRIMINANT_FACTOR(b_value, d_value) % prime == 0
        assert valuation == 120 and nullities == [64, 36, 16, 4, 0]
        print(f"Verified valuation {valuation} at b={b_value}, d={d_value} modulo {prime}.", flush=True)


def nodal_parameter_numerators():
    """Return numerators of b=(L(s)+z)/256 and d=D(s)/8."""
    s = D
    d_numerator = s*s-9
    b_numerator = s**4+8*s**3+18*s*s-27
    # In the substitution B represents z. The relation is 4096 times Delta.
    shifted = b_numerator+B
    discriminant = (shifted**2-(2*d_numerator**2+72*d_numerator+432)*shifted
                    +d_numerator**4+8*d_numerator**3)
    assert discriminant == B*(16*s**3+B)
    return b_numerator, d_numerator


def nodal_constant_matrix(shifted):
    # At z=0, substitute the nodal parameterization and clear powers of two.
    b, d = nodal_parameter_numerators()
    b = fmpz_poly([b[0, i] for i in range(5)])
    d = fmpz_poly([d[0, i] for i in range(3)])
    exponents = {exponent for row in shifted for entry in row for exponent, _ in entry.terms()}
    scale = max(8*i+3*j for i, j in exponents)
    b_powers = [b**i for i in range(max(i for i, _ in exponents)+1)]
    d_powers = [d**j for j in range(max(j for _, j in exponents)+1)]
    monomials = {(i, j): 2**(scale-8*i-3*j)*b_powers[i]*d_powers[j] for i, j in exponents}
    def divide_content(entries):
        common = fmpz_poly()
        for entry in entries:
            common = common.gcd(entry)
            if common == 1:
                break
        assert common
        return [entry//common for entry in entries]

    rows = [divide_content([sum((coefficient*monomials[exponent]
                                 for exponent, coefficient in entry.terms()), fmpz_poly())
                            for entry in row]) for row in shifted]
    columns = [divide_content(column) for column in zip(*rows)]
    return [[RING.from_dict({(0, i): coefficient for i, coefficient in enumerate(entry.coeffs())
                             if coefficient})
             for entry in row] for row in zip(*columns)]


def verify_nodal_bound(matrix, relations=2, degree=10):
    shifted, _ = strip_parameter_power(matrix)
    constant = nodal_constant_matrix(shifted)
    # The artificial first jet identifies each exact constant-row relation with
    # its coefficient vector. The same independent vectors annihilate the
    # constant term of the actual jet, whose higher coefficients are immaterial.
    for i, row in enumerate(constant):
        row[i] += B
    _, exponent = strip_parameter_relations(constant, degree, sparse_only=True, limit=relations)
    assert exponent == relations
    print(f"Verified that the discriminant to power {exponent} divides the fourth determinant.", flush=True)


def verify_nodal_profiles():
    prime = 65537
    b_numerator, d_numerator = nodal_parameter_numerators()

    def verify_matrix(index, matrix):
        expected = [4*k*k for k in range(index, -1, -1)]
        for s in (5, 7):
            d_value = int(d_numerator(0, s))//8
            for sign in (1, -1):
                b_value = int(b_numerator(0, sign*s))*pow(256, -1, prime) % prime
                assert DISCRIMINANT_FACTOR(b_value, d_value) % prime == 0
                valuation, nullities = local_determinant_valuation(matrix, prime, b_value, d_value)
                assert nullities == expected and valuation == sum(expected)
                print(f"Square {index}, b={b_value}, d={d_value}: {nullities}.", flush=True)

    verify_matrix(1, first_square.reduced_matrix())
    reduced = second_square.reduced_matrix()
    verify_matrix(2, [reduced[i] for i in second_square.SELECTED_ROWS])
    verify_matrix(3, third_square.square_rows(third_square.residual_matrix()))
    verify_matrix(4, square_rows(residual_matrix()))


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


def valuation_at_zero(polynomial):
    return next(i for i, coefficient in enumerate(polynomial.coeffs()) if coefficient)


def integer_determinant(rows):
    row_contents = [gcd(*row) or 1 for row in rows]
    divided = [[value//common for value in row] for row, common in zip(rows, row_contents)]
    column_contents = [gcd(*column) or 1 for column in zip(*divided)]
    primitive = [[value//common for value, common in zip(row, column_contents)] for row in divided]
    return int(fmpz_mat(primitive).det()) * prod(row_contents) * prod(column_contents)


def verify_bivariate_controls(matrix):
    shifted, extracted = strip_parameter_power(matrix)
    levels = [bivariate_level(order) for order in (12, 24, 36, 48)]
    controls = ((1, 1), (1, 2), (2, 1), (2, 2), (3, -1), (3, 4))
    for b, d in controls:
        discriminant = int(DISCRIMINANT_FACTOR(b, d))
        level_product = prod(int(level(b, d)) for level in levels)
        assert b and discriminant and level_product
        expected = 2**2106 * 3**879 * b**(1577-extracted) * discriminant**120 * level_product
        actual = integer_determinant([[int(entry(b, d)) for entry in row] for row in shifted])
        assert actual == expected, (b, d)
        print(f"Verified the proposed product over the integers at b={b}, d={d}.", flush=True)


def pack_parameter_coefficients(matrix, prime):
    """Store each coefficient in b as a modular polynomial in d."""
    zero = nmod_poly([], prime)

    def packed(entry):
        coefficients = [[] for _ in range(entry.degrees()[0]+1)]
        for (i, j), value in entry.terms():
            series = coefficients[int(i)]
            degree = int(j)
            series.extend([0]*(degree+1-len(series)))
            series[degree] = int(value) % prime
        return [nmod_poly(series, prime) if series else zero for series in coefficients]

    return [[packed(entry) for entry in row] for row in matrix]


def grid_fingerprint(matrix, levels, prime, extracted):
    digest = sha256(repr(("fourth-grid-v1", prime, extracted, PROVED_BOUNDARY, EXPECTED_BOUNDARY,
                          DETERMINANT_BOUNDS, (2106, 879))).encode())
    for row in [*matrix, [DISCRIMINANT_FACTOR, *levels]]:
        for entry in row:
            terms = sorted((int(b), int(d), int(value)) for (b, d), value in entry.terms())
            digest.update(repr(terms).encode())
        digest.update(b"\n")
    return digest.hexdigest()


def verify_modular_slices(matrix, prime, parameters, native=None, check_local=False, start=0, checkpoint=None):
    parameters = tuple(parameters)
    shifted, extracted = strip_parameter_power(matrix)
    levels = [bivariate_level(order) for order in (12, 24, 36, 48)]
    bounds = proved_quotient_bounds()
    if checkpoint is not None:
        if not check_local:
            raise ValueError("Grid checkpoints require the local boundary replay.")
        if not __debug__:
            raise RuntimeError("Grid checkpoints require Python assertions to be enabled.")
        run_id = grid_fingerprint(shifted, levels, prime, extracted)
        checkpoint.execute("""
            CREATE TABLE IF NOT EXISTS verified_slices (
                run_id TEXT, grid_index INTEGER, parameter TEXT, evaluations INTEGER,
                PRIMARY KEY (run_id, grid_index)
            )
        """)
        checkpoint.commit()
    packed_matrix = None

    def record_slice(index, parameter, evaluations):
        if checkpoint is not None:
            with checkpoint:
                checkpoint.execute("INSERT OR IGNORE INTO verified_slices VALUES (?, ?, ?, ?)",
                                   (run_id, index, str(parameter), evaluations))

    @cache
    def d_power(parameter, exponent):
        return pow(parameter, exponent, prime)

    def specialize_slice(polynomial, parameter):
        coefficients = [0]*(polynomial.degrees()[0]+1)
        for (i, j), coefficient in polynomial.terms():
            coefficients[i] = (coefficients[i]+int(coefficient)*d_power(parameter, int(j))) % prime
        return nmod_poly(coefficients, prime)

    b = nmod_poly([0, 1], prime)
    scale = pow(2, 2106, prime)*pow(3, 879, prime) % prime
    for index, parameter in enumerate(parameters, start=start):
        remaining = quotient_slice_size(bounds, index)
        if not remaining:
            break
        if checkpoint is not None:
            recorded = checkpoint.execute(
                "SELECT parameter, evaluations FROM verified_slices WHERE run_id=? AND grid_index=?",
                (run_id, index)
            ).fetchone()
            if recorded is not None:
                count = max(0, remaining-remaining_boundary_degree())
                if recorded != (str(parameter), count):
                    raise ValueError(f"Unexpected checkpoint record for grid index {index}.")
                print(f"F{prime}: reused verified slice {index} at d={parameter}.", flush=True)
                continue
        discriminant = specialize_slice(DISCRIMINANT_FACTOR, parameter)
        level_product = prod(specialize_slice(level, parameter) for level in levels)
        parameter_order, nodal_order = EXPECTED_BOUNDARY
        local_targets = []
        if check_local:
            roots = [int(root) for root, multiplicity in discriminant.roots() if multiplicity == 1]
            if len(roots) != 2 or not all(roots) or not all(level_product(x) for x in (0, *roots)):
                raise ValueError(f"Slice d={parameter} requires disjoint and split boundary factors.")
            local_targets = [(0, parameter_order-extracted), *((root, nodal_order) for root in roots)]
            if native is None:
                for root, target in local_targets:
                    order, _ = local_determinant_valuation(shifted, prime, root, parameter)
                    assert order >= target, (prime, parameter, root, order)
            remaining = max(0, remaining-remaining_boundary_degree())
            if remaining == 0 and native is None:
                record_slice(index, parameter, 0)
                print(f"F{prime}: verified the entire slice d={parameter} by its local orders.", flush=True)
                continue
        samples = []
        if remaining:
            excluded = b*discriminant*level_product
            expected = scale*b**(parameter_order-extracted)*discriminant**nodal_order*level_product
            for value in range(prime):
                if excluded(value):
                    samples.append((value, int(expected(value))))
                    if len(samples) == remaining:
                        break
        assert len(samples) == remaining
        if packed_matrix is None and len(parameters) > 3:
            packed_matrix = pack_parameter_coefficients(shifted, prime)
        if packed_matrix is None:
            specialized = [[specialize_slice(entry, parameter) for entry in row] for row in shifted]
        else:
            specialized = [[nmod_poly([int(f(parameter)) for f in entry], prime) for entry in row]
                           for row in packed_matrix]
        if native is not None:
            packed = array("Q", (prime, len(specialized), len(samples), len(local_targets)))
            for row in specialized:
                for entry in row:
                    coefficients = list(map(int, entry.coeffs()))
                    packed.append(len(coefficients))
                    packed.extend(coefficients)
            for point in local_targets+samples:
                packed.extend(point)
            run([native], input=packed.tobytes(), check=True)
        else:
            longest = max(len(entry) for row in specialized for entry in row)
            if longest and (prime-1)**2*longest < 2**63:
                entries = [[[((i, 0), int(value)) for i, value in enumerate(entry.coeffs()) if value]
                            for entry in row] for row in specialized]
                evaluate = sparse_evaluator(entries, prime)
            else:
                def evaluate(value, _):
                    return nmod_mat([[int(entry(value)) for entry in row] for row in specialized], prime)
            for value, determinant in samples:
                assert evaluate(value, 0).det() == determinant, (prime, value, parameter)
        record_slice(index, parameter, len(samples))
        print(f"F{prime}: verified slice {index} at d={parameter} with {len(samples)} evaluations.", flush=True)


def split_grid_parameters(prime, count):
    """Select distinct split slices that keep the local boundary factors disjoint."""
    levels = [bivariate_level(order) for order in (12, 24, 36, 48)]
    packed_levels, = pack_parameter_coefficients([levels], prime)
    inverse_eight = pow(8, -1, prime)
    inverse_256 = pow(256, -1, prime)
    parameters = []
    # Restrict s to one representative of each nonzero pair {s,-s}.
    for s in range(1, (prime+1)//2):
        parameter = (s*s-9)*inverse_eight % prime
        center = s**4+18*s*s-27
        roots = ((center+8*s**3)*inverse_256 % prime, (center-8*s**3)*inverse_256 % prime)
        if not all(roots):
            continue
        specialized = [nmod_poly([int(f(parameter)) for f in level], prime) for level in packed_levels]
        if not all(level(root) for root in (0, *roots) for level in specialized):
            continue
        parameters.append(parameter)
        if len(parameters) == count:
            return parameters
    raise ValueError(f"Only {len(parameters)} eligible split slices over F{prime}, needs {count}.")


def modular_grid_size():
    bounds = proved_quotient_bounds()
    return sum(quotient_slice_size(bounds, index) > 0 for index in range(bounds[1]+1))


def checkpoint_intervals(indices):
    spans = []
    for index in indices:
        if spans and index == spans[-1][1]:
            spans[-1] = (spans[-1][0], index+1)
        else:
            spans.append((index, index+1))
    return ", ".join(f"[{start}, {stop})" for start, stop in spans) or "none"


def report_grid_checkpoint(path):
    uri = Path(path).resolve().as_uri()+"?mode=ro"
    with closing(connect(uri, uri=True)) as db:
        rows = db.execute("SELECT run_id, grid_index, evaluations FROM verified_slices "
                          "ORDER BY run_id, grid_index").fetchall()
    runs = {}
    for run_id, index, evaluations in rows:
        runs.setdefault(run_id, {})[index] = evaluations
    if not runs:
        print("No saved grid positions.")
    total = modular_grid_size()
    bounds = proved_quotient_bounds()
    for run_id, positions in runs.items():
        for index, evaluations in positions.items():
            if not 0 <= index < total or evaluations != max(0, quotient_slice_size(bounds, index)-
                                                             remaining_boundary_degree()):
                raise ValueError(f"Inconsistent checkpoint record for grid index {index}.")
        print(f"{run_id}: {len(positions)}/{total} positions, {sum(positions.values())} determinant evaluations.")
        print(f"Verified indices: {checkpoint_intervals(positions)}")
        print(f"Pending indices: {checkpoint_intervals(i for i in range(total) if i not in positions)}")


def verify_modular_grid(matrix, prime, native=None, window=None, checkpoint_path=None):
    total = modular_grid_size()
    start, count = window if window is not None else (0, total)
    stop = start+count
    if start < 0 or count < 1 or stop > total:
        raise ValueError(f"Grid window must be contained in the {total} slices.")
    parameters = split_grid_parameters(prime, stop)[start:]
    if checkpoint_path is None:
        verify_modular_slices(matrix, prime, parameters, native, check_local=True, start=start)
    else:
        with closing(connect(checkpoint_path, timeout=30)) as checkpoint:
            verify_modular_slices(matrix, prime, parameters, native, check_local=True, start=start,
                                  checkpoint=checkpoint)
    if start == 0 and stop == total:
        print(f"Verified the full fourth determinant identity over F{prime}.", flush=True)
    else:
        print(f"F{prime}: verified grid indices [{start}, {stop}) of {total}.", flush=True)


def verify_integer_tate_line(matrix):
    specialized = [[specialize(entry) for entry in row] for row in matrix]
    row_degrees, column_degrees = determinant_degree_bounds(specialized)
    degree = sum(row_degrees) + sum(column_degrees)
    assert degree == 2034

    valuations = [[valuation_at_zero(entry) if entry else degree for entry in row] for row in specialized]
    row_orders = [min(row) for row in valuations]
    column_orders = [min(order - row_order for order, row_order in zip(column, row_orders))
                     for column in zip(*valuations)]
    stripped_power = sum(row_orders) + sum(column_orders)
    assert stripped_power == 1374
    constant = fmpz_mat([[entry[row_orders[i]+column_orders[j]] for j, entry in enumerate(row)]
                         for i, row in enumerate(specialized)])
    rank = constant.rank()
    assert rank == 87
    # Independent constant row operations give one extra factor of b for each
    # row of the stripped matrix that vanishes at zero.
    common_power = stripped_power + len(specialized) - rank

    # Homogenize each entry to its row-plus-column degree. Every determinant term
    # then acquires the same denominator power at a rational abscissa.
    entries = [[[(k, row_degrees[i]+column_degrees[j]-k, int(value))
                 for k, value in enumerate(entry.coeffs()) if value]
                for j, entry in enumerate(row)] for i, row in enumerate(specialized)]
    largest_degree = max(k+l for row in entries for entry in row for k, l, _ in entry)
    level_factors = [primitive_level(order) for order in (12, 24, 36, 48)]
    degree_gap = degree - (1697 + 120 + sum(f.degree() for f in level_factors))
    assert degree_gap == 97

    points = sorted(((p, q) for p, q in product(range(-50, 51), range(1, 51)) if gcd(p, q) == 1),
                    key=lambda point: (max(abs(point[0]), point[1]), point[1], point[0]))
    abscissae = [(p, q) for p, q in points if p][:degree-common_power+1]
    assert len(abscissae) == degree-common_power+1
    for p, q in abscissae:
        powers_p = [p**k for k in range(largest_degree+1)]
        powers_q = [q**k for k in range(largest_degree+1)]
        powers = [[p_power*q_power for q_power in powers_q] for p_power in powers_p]
        evaluated = [[sum(c*powers[k][l] for k, l, c in entry) for entry in row]
                     for row in entries]
        actual = integer_determinant(evaluated)
        expected = 2**2106 * 3**879 * p**1697 * (16*p-27*q)**120 * q**degree_gap
        for factor in level_factors:
            expected *= sum(int(value)*p**i*q**(factor.degree()-i) for i, value in enumerate(factor.coeffs()))
        assert actual == expected, (p, q)
    print(f"Verified the integer fourth determinant at {len(abscissae)} nonzero rational abscissae.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    line = parser.add_mutually_exclusive_group()
    line.add_argument("--tate-line", action="store_true", help="factor the d=0 determinant modulo 65537")
    line.add_argument("--integer-line", action="store_true", help="factor the d=0 determinant over the integers")
    line.add_argument("--bivariate-bounds", action="store_true", help="bound a direct bivariate CRT replay")
    line.add_argument("--bivariate-controls", action="store_true", help="test the proposed product off d=0")
    line.add_argument("--modular-slices", type=int, nargs="+", metavar="D",
                      help="verify complete determinant slices at the given d-values")
    line.add_argument("--modular-grid", action="store_true", help="verify the complete split-slice grid")
    line.add_argument("--grid-status", metavar="DATABASE", help="show checkpointed grid coverage")
    parser.add_argument("--slice-prime", type=int, default=65537, help="prime for the modular slice checks")
    parser.add_argument("--native-slices", metavar="EXECUTABLE", help="use the compiled FLINT slice evaluator")
    parser.add_argument("--grid-window", type=int, nargs=2, metavar=("START", "COUNT"),
                        help="verify consecutive zero-based indices of the modular grid")
    parser.add_argument("--grid-checkpoint", metavar="DATABASE", help="save and reuse verified grid slices")
    parser.add_argument("--slice-boundaries", action="store_true",
                        help="verify local orders on each split slice to shorten its interpolation")
    line.add_argument("--local-controls", action="store_true", help="verify three local valuation controls")
    line.add_argument("--nodal-profiles", action="store_true", help="compare the first four nodal profiles")
    line.add_argument("--nodal-bound", type=int, nargs="?", const=2, metavar="RELATIONS",
                      help="verify the requested number of independent nodal relations")
    parser.add_argument("--nodal-degree", type=int, default=10,
                        help="maximum parameter degree of nodal relations")
    line.add_argument("--level-factors", action="store_true", help="verify the four primitive level factors")
    line.add_argument("--parameter-bound", action="store_true", help="verify the uniform b-valuation bound")
    parser.add_argument("--relation-degree", type=int, default=0,
                        help="maximum d-degree of row relations in the parameter bound")
    parser.add_argument("--sparse-relations", action="store_true",
                        help="skip higher-degree candidates whose sparse exact solve fails")
    args = parser.parse_args()
    if args.nodal_bound is not None and args.nodal_bound < 1:
        parser.error("require at least one nodal relation")
    if args.nodal_degree < 0:
        parser.error("nodal relation degree must be nonnegative")
    if (args.grid_window or args.grid_checkpoint) and not args.modular_grid:
        parser.error("--grid-window and --grid-checkpoint require --modular-grid")
    if args.modular_slices or args.modular_grid:
        prime = args.slice_prime
        if prime <= 608 or not isprime(prime):
            parser.error("modular slice checks require a prime above 608")
        if args.modular_slices and len({value % prime for value in args.modular_slices}) != len(args.modular_slices):
            parser.error("modular slice parameters must be distinct in the field")
    elif args.native_slices or args.slice_boundaries:
        parser.error("--native-slices and --slice-boundaries require a modular replay")
    if args.level_factors:
        verify_level_factors()
        raise SystemExit(0)
    if args.nodal_profiles:
        verify_nodal_profiles()
        raise SystemExit(0)
    if args.grid_status is not None:
        report_grid_checkpoint(args.grid_status)
        raise SystemExit(0)
    matrix = square_rows(residual_matrix())
    if args.tate_line:
        verify_tate_line(matrix)
    elif args.integer_line:
        verify_integer_tate_line(matrix)
    elif args.bivariate_bounds:
        estimate_bivariate_replay(matrix)
    elif args.bivariate_controls:
        verify_bivariate_controls(matrix)
    elif args.modular_slices:
        verify_modular_slices(matrix, args.slice_prime, args.modular_slices, args.native_slices,
                              check_local=args.slice_boundaries)
    elif args.modular_grid:
        verify_modular_grid(matrix, args.slice_prime, args.native_slices, args.grid_window, args.grid_checkpoint)
    elif args.local_controls:
        verify_local_controls(matrix)
    elif args.nodal_bound is not None:
        verify_nodal_bound(matrix, args.nodal_bound, args.nodal_degree)
    elif args.parameter_bound:
        if args.relation_degree < 0:
            parser.error("relation degree must be nonnegative")
        verify_parameter_bound(matrix, args.relation_degree, sparse_only=args.sparse_relations)
    else:
        verify_generic_rank(matrix)
        print("Verified the fourth square presentation and generic rank in every admissible characteristic.")
