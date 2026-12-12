"""Reconstruct and certify a third-square kernel vector on the order-24 locus."""

from argparse import ArgumentParser

import numpy as np
from flint import nmod_mat, nmod_mpoly_ctx, nmod_poly
from scipy.sparse import csr_matrix

from first_square import B, ONE, RING, ZERO, multiplication_kernel_constraints, normalize, reduce_by_units
from second_square import order_twenty_four_factor, remove_parameter_units

PRIMES = (65537, 65539, 65543, 65551, 65557, 65563, 65579, 65581, 65587, 65599)
WEIGHT_BOUND = 46
INTEGRAL_SCALE = 36232562696134089043305


def square_rows(matrix):
    # Each left coefficient is invertible on the admissible Tate family.
    relations = (
        (34, ONE, 31, -ONE, 32, 48*ONE),
        (36, 48*ONE, 33, ONE, 35, -ONE),
        (41, 3*ONE, 39, ONE, 40, -B**2),
        (63, 3*B, 61, ONE, 62, -ONE),
        (66, 3*B, 64, ONE, 65, ONE),
        (77, ONE, 75, ONE, 76, -48*B**3),
        (80, ONE, 78, ONE, 79, 144*B**3),
        (83, ONE, 81, ONE, 82, -192*B**2),
        (88, 384*B**2, 85, -ONE, 86, ONE),
        (100, ONE, 98, ONE, 99, -144*B**3),
        (103, ONE, 101, ONE, 102, -288*B**3),
        (106, ONE, 104, ONE, 105, -48*B**2),
    )
    for row, scalar, first, left, second, right in relations:
        assert [scalar*entry for entry in matrix[row]] == [
            left*a + right*b for a, b in zip(matrix[first], matrix[second])
        ]
    omitted = {relation[0] for relation in relations}
    return [row for i, row in enumerate(matrix) if i not in omitted]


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


def sparse_evaluator(rows, prime):
    row_count, column_count = len(rows), len(rows[0])
    entries = [entry for row in rows for entry in row]
    monomials = sorted({e for terms in entries for e, _ in terms})
    indices = {exponent: i for i, exponent in enumerate(monomials)}
    values, column_indices, offsets = [], [], [0]
    for terms in entries:
        for exponent, coefficient in terms:
            values.append(coefficient % prime)
            column_indices.append(indices[exponent])
        offsets.append(len(values))
    assert max(map(len, entries))*(prime - 1)**2 < 2**63
    evaluator = csr_matrix((np.array(values, dtype=np.int64), column_indices, offsets),
                           shape=(len(entries), len(monomials)))
    b_indices = np.array([i for i, _ in monomials])
    d_indices = np.array([j for _, j in monomials])
    b_degree, d_degree = int(b_indices.max()), int(d_indices.max())

    def evaluate(b, d):
        b_powers = np.array([pow(b, i, prime) for i in range(b_degree + 1)])
        d_powers = np.array([pow(d, i, prime) for i in range(d_degree + 1)])
        powers = b_powers[b_indices]*d_powers[d_indices] % prime
        return nmod_mat(row_count, column_count, (evaluator @ powers % prime).tolist(), prime)

    return evaluate


def admissible_points(curve_terms, prime, *, first_d=1):
    degree = max(i for i, _, _ in curve_terms)
    for d in range(first_d, prime):
        fiber_coefficients = [0]*(degree + 1)
        for i, j, coefficient in curve_terms:
            fiber_coefficients[i] = (fiber_coefficients[i] + coefficient*pow(d, j, prime)) % prime
        for root, _ in nmod_poly(fiber_coefficients, prime).roots():
            b = int(root)
            discriminant = 16*b*b - 8*b*d*d - 36*b*d - 27*b + d**4 + d**3
            if b*discriminant % prime:
                yield b, d


def sample_kernels(rows, curve_terms, sample_count, prime):
    evaluate = sparse_evaluator(rows, prime)
    samples = []
    for b, d in admissible_points(curve_terms, prime):
        specialized = evaluate(b, d)
        kernel, dimension = specialized.nullspace()
        assert dimension > 0
        if dimension != 1 or not kernel[0, 0]:
            continue
        scale = pow(int(kernel[0, 0]), -1, prime)
        samples.append((b, d, [int(kernel[i, 0])*scale % prime for i in range(len(rows[0]))]))
        if len(samples) == sample_count:
            return samples
    raise ValueError("too few admissible samples for interpolation")


def canonical_denominators(evaluation, annihilator, kernel_values, prime):
    """Intersect the denominator constraints before interpolating the numerators."""
    sampled_basis = evaluation
    coefficient_basis = None
    annihilator_values = np.array(annihilator.entries(), dtype=np.int64).reshape(
        annihilator.nrows(), annihilator.ncols()
    )
    for column in range(1, kernel_values.shape[1]):
        weighted = nmod_mat((annihilator_values*kernel_values[:, column] % prime).tolist(), prime)
        width = sampled_basis.ncols()
        kernel, dimension = (weighted*sampled_basis).nullspace()
        if not dimension:
            raise ValueError("denominator constraints have trivial intersection")
        if dimension == width:
            continue
        basis_change = nmod_mat(width, dimension,
                                [kernel[i, j] for i in range(width) for j in range(dimension)], prime)
        sampled_basis = sampled_basis*basis_change
        coefficient_basis = basis_change if coefficient_basis is None else coefficient_basis*basis_change
    assert coefficient_basis is not None
    canonical, dimension = coefficient_basis.transpose().rref()
    assert dimension == coefficient_basis.ncols()
    return canonical.transpose(), dimension


def interpolate_witness(rows, level, prime, weight_bound=WEIGHT_BOUND, *, canonical=False):
    ring = nmod_mpoly_ctx.get(("b", "d"), prime)
    curve_terms = [(int(i), int(j), int(value) % prime) for (i, j), value in level.terms()]
    curve = ring.from_dict({(i, j): value for i, j, value in curve_terms})
    factors = curve.factor()[1]
    assert len(factors) == 1 and factors[0][1] == 1

    # Reduce the common denominator and every numerator to standard monomials.
    basis = [(i, j) for i in range(max(i for i, _, _ in curve_terms))
             for j in range(weight_bound - 2*i + 1)]
    dimension = len(basis)
    samples = sample_kernels(rows, curve_terms, dimension + 80, prime)
    values = np.array([[pow(b, i, prime)*pow(d, j, prime) % prime for i, j in basis] for b, d, _ in samples],
                      dtype=np.int64)
    kernel_values = np.array([v for _, _, v in samples], dtype=np.int64)
    evaluation = nmod_mat(values.tolist(), prime)
    left_columns, deficiency = evaluation.transpose().nullspace()
    assert deficiency == len(samples) - dimension
    annihilator = nmod_mat(deficiency, len(samples),
                           [int(left_columns[row, col]) for col in range(deficiency) for row in range(len(samples))],
                           prime)
    if canonical:
        denominators, count = canonical_denominators(evaluation, annihilator, kernel_values, prime)
    else:
        constraints = []
        for column in range(1, len(rows[0])):
            weighted = nmod_mat((values*kernel_values[:, column, None] % prime).tolist(), prime)
            constraints.extend(int(entry) for entry in (annihilator*weighted).entries())
        denominators, count = nmod_mat(len(constraints)//dimension, dimension, constraints, prime).nullspace()
    assert count > 0
    pivots, rank = evaluation.transpose().rref()
    assert rank == dimension
    independent = [next(j for j in range(len(samples)) if pivots[i, j]) for i in range(dimension)]
    inverse = nmod_mat([values[j].tolist() for j in independent], prime).inv()

    # Interpolation finds the witness. Polynomial reduction is the proof.
    for col in range(count):
        denominator = evaluation*nmod_mat(dimension, 1, [int(denominators[i, col]) for i in range(dimension)], prime)
        target = nmod_mat([[int(denominator[j, 0])*int(v) % prime for v in kernel_values[j]] for j in independent], prime)
        coefficients = inverse*target
        witness = [ring.from_dict({e: int(coefficients[k, i]) for k, e in enumerate(basis) if coefficients[k, i]})
                   for i in range(len(rows[0]))]
        if any(witness) and all(not (sum((ring.from_dict({e: c % prime for e, c in entry})*value for entry, value in zip(row, witness)),
                                         ring.constant(0)) % curve) for row in rows):
            return [{tuple(map(int, e)): int(c) for e, c in value.terms()} for value in witness]
    raise ValueError("interpolation did not produce an exact kernel vector")


def lift_witness(images, scale, normalization):
    combined = None
    modulus = 1
    for prime, image in images:
        assert image[0][normalization] == 1
        if combined is None:
            combined = [dict() for _ in image]
        inverse = pow(modulus, -1, prime)
        for current, residue in zip(combined, image):
            for exponent in current.keys() | residue.keys():
                value = current.get(exponent, 0)
                target = scale*residue.get(exponent, 0)
                current[exponent] = value + modulus*((target - value)*inverse % prime)
        modulus *= prime
        print(f"Reconstructed integral witness modulo {modulus.bit_length()} bits", flush=True)
    assert combined is not None
    half = modulus // 2
    return [RING.from_dict({exponent: value if value <= half else value - modulus
                           for exponent, value in polynomial.items()}) for polynomial in combined]


def reconstruct_witness(rows, level):
    # The final integer row identities are independent of how the scale was obtained.
    images = ((prime, interpolate_witness(rows, level, prime)) for prime in PRIMES)
    return lift_witness(images, INTEGRAL_SCALE, (15, 4))


def verify(modular=False):
    polynomials = residual_matrix()
    assert len(square_rows(polynomials)) == len(polynomials[0])
    rows = [[[(tuple(map(int, exponents)), int(value)) for exponents, value in p.terms()]
             for p in row] for row in polynomials]
    level = order_twenty_four_factor()
    if modular:
        interpolate_witness(rows, level, PRIMES[0])
        print("Verified a nonzero third-square kernel vector modulo the order-24 factor in characteristic 65537")
        return
    witness = reconstruct_witness(rows, level)
    assert any(witness) and all(not value or value.degrees()[0] < 16 for value in witness)
    assert all(not (sum((entry*value for entry, value in zip(row, witness)), ZERO) % level)
               for row in polynomials)
    print("Verified the integer third-square kernel vector modulo the order-24 factor")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--modular", action="store_true", help="check only the smaller certificate in characteristic 65537")
    verify(parser.parse_args().modular)
