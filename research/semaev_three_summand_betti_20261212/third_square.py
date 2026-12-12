"""Verify a third-square kernel vector on the order-24 locus in characteristic 65537."""

import numpy as np
from flint import nmod_mat, nmod_mpoly_ctx, nmod_poly
from scipy.sparse import csr_matrix

from first_square import ZERO, multiplication_kernel_constraints, normalize, reduce_by_units
from second_square import order_twenty_four_factor, remove_parameter_units

PRIME = 65537
WEIGHT_BOUND = 64


def residual_matrix():
    rows, columns = multiplication_kernel_constraints(11, 12)
    assert columns == 2016
    rows, pivots = reduce_by_units(rows, columns, primitive=True)
    assert pivots == 1909
    distinct = []
    for row in rows:
        normalized = normalize(row)
        if normalized not in distinct:
            distinct.append(normalized)
    remaining = sorted({column for row in distinct for column in row})
    assert len(distinct) == 119 and len(remaining) == 107
    matrix = [remove_parameter_units([row.get(column, ZERO) for column in remaining]) for row in distinct]
    return list(map(list, zip(*(remove_parameter_units(column) for column in zip(*matrix)))))


def sample_kernels(rows, curve_terms, sample_count):
    row_count, column_count = len(rows), len(rows[0])
    entries = [entry for row in rows for entry in row]
    monomials = sorted({e for terms in entries for e, _ in terms})
    indices = {exponent: i for i, exponent in enumerate(monomials)}
    values, column_indices, offsets = [], [], [0]
    for terms in entries:
        for exponent, coefficient in terms:
            values.append(coefficient % PRIME)
            column_indices.append(indices[exponent])
        offsets.append(len(values))
    assert max(map(len, entries))*(PRIME - 1)**2 < 2**63
    evaluator = csr_matrix((np.array(values, dtype=np.int64), column_indices, offsets),
                           shape=(len(entries), len(monomials)))
    samples = []
    for d in range(1, PRIME):
        fiber_coefficients = [0]*17
        for i, j, coefficient in curve_terms:
            fiber_coefficients[i] = (fiber_coefficients[i] + coefficient*pow(d, j, PRIME)) % PRIME
        for root, _ in nmod_poly(fiber_coefficients, PRIME).roots():
            b = int(root)
            discriminant = 16*b*b - 8*b*d*d - 36*b*d - 27*b + d**4 + d**3
            if not b*discriminant % PRIME:
                continue
            powers = np.array([pow(b, i, PRIME)*pow(d, j, PRIME) % PRIME for i, j in monomials], dtype=np.int64)
            specialized = nmod_mat(row_count, column_count, (evaluator @ powers % PRIME).tolist(), PRIME)
            kernel, dimension = specialized.nullspace()
            assert dimension > 0
            if dimension != 1 or not kernel[0, 0]:
                continue
            scale = pow(int(kernel[0, 0]), -1, PRIME)
            samples.append((b, d, [int(kernel[i, 0])*scale % PRIME for i in range(column_count)]))
            if len(samples) == sample_count:
                return samples
    raise ValueError("too few admissible samples for interpolation")


def verify():
    polynomials = residual_matrix()
    rows = [[[(tuple(map(int, exponents)), int(value) % PRIME) for exponents, value in p.terms()]
             for p in row] for row in polynomials]
    ring = nmod_mpoly_ctx.get(("b", "d"), PRIME)
    curve_terms = [(int(i), int(j), int(value) % PRIME) for (i, j), value in order_twenty_four_factor().terms()]
    curve = ring.from_dict({(i, j): value for i, j, value in curve_terms})
    factors = curve.factor()[1]
    assert len(factors) == 1 and factors[0][1] == 1

    # A common denominator and all column numerators have b-degree below 16.
    basis = [(i, j) for i in range(16) for j in range(WEIGHT_BOUND - 2*i + 1)]
    dimension = len(basis)
    samples = sample_kernels(rows, curve_terms, dimension + 8)
    values = np.array([[pow(b, i, PRIME)*pow(d, j, PRIME) % PRIME for i, j in basis] for b, d, _ in samples],
                      dtype=np.int64)
    kernel_values = np.array([v for _, _, v in samples], dtype=np.int64)
    evaluation = nmod_mat(values.tolist(), PRIME)
    left_columns, deficiency = evaluation.transpose().nullspace()
    assert deficiency == len(samples) - dimension
    annihilator = nmod_mat(deficiency, len(samples),
                           [int(left_columns[row, col]) for col in range(deficiency) for row in range(len(samples))],
                           PRIME)
    constraints = []
    for column in range(1, len(rows[0])):
        weighted = nmod_mat((values*kernel_values[:, column, None] % PRIME).tolist(), PRIME)
        constraints.extend(int(entry) for entry in (annihilator*weighted).entries())
    denominators, count = nmod_mat(len(constraints)//dimension, dimension, constraints, PRIME).nullspace()
    assert count > 0
    pivots, rank = evaluation.transpose().rref()
    assert rank == dimension
    independent = [next(j for j in range(len(samples)) if pivots[i, j]) for i in range(dimension)]
    inverse = nmod_mat([values[j].tolist() for j in independent], PRIME).inv()

    # Interpolation finds the witness. Polynomial reduction is the proof.
    for col in range(count):
        denominator = evaluation*nmod_mat(dimension, 1, [int(denominators[i, col]) for i in range(dimension)], PRIME)
        target = nmod_mat([[int(denominator[j, 0])*int(v) % PRIME for v in kernel_values[j]] for j in independent], PRIME)
        coefficients = inverse*target
        witness = [ring.from_dict({e: int(coefficients[k, i]) for k, e in enumerate(basis) if coefficients[k, i]})
                   for i in range(len(rows[0]))]
        if any(witness) and all(not (sum((ring.from_dict(dict(entry))*value for entry, value in zip(row, witness)),
                                         ring.constant(0)) % curve) for row in rows):
            print("Verified a nonzero third-square kernel vector modulo the order-24 factor")
            return
    raise ValueError("interpolation did not produce an exact kernel vector")


if __name__ == "__main__":
    verify()
