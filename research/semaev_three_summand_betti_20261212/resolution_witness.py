"""Construct and verify minimal generators and syzygies on exact fixtures."""

from itertools import product

from flint import nmod_mat

from endpoint import exponent_sum, norm_matrix, terms
from first_square import DISCRIMINANT_FACTOR, QUADRICS


def column_matrix(columns, height, prime):
    entries = [entry for row in zip(*columns) for entry in row]
    return nmod_mat(height, len(columns), entries, prime)


def kernel(matrix):
    basis, dimension = matrix.nullspace()
    columns = [[int(basis[i, j]) for i in range(basis.nrows())] for j in range(dimension)]
    assert matrix*column_matrix(columns, matrix.ncols(), matrix.modulus()) == nmod_mat(
        matrix.nrows(), dimension, matrix.modulus()
    )
    return columns


def coordinates(shifts, degree):
    return [(slot, monomial) for slot, shift in enumerate(shifts) for monomial in terms(degree-shift)]


def products(vectors, shifts, degree):
    coordinate = {entry: i for i, entry in enumerate(coordinates(shifts, degree))}
    result = []
    for source_degree, vector in vectors:
        source = coordinates(shifts, source_degree)
        for monomial in terms(degree-source_degree):
            column = [0]*len(coordinate)
            for (slot, exponent), coefficient in zip(source, vector, strict=True):
                column[coordinate[slot, exponent_sum(exponent, monomial)]] = coefficient
            result.append(column)
    return result


def extend_basis(spanning, candidates, height, prime):
    reduced, rank = column_matrix(spanning+candidates, height, prime).rref()
    pivots = [next(j for j, entry in enumerate(row) if entry) for row in reduced.tolist()[:rank]]
    return rank, [candidates[j-len(spanning)] for j in pivots if j >= len(spanning)]


def relation_rank_at(shifts, relations, point, prime):
    columns = []
    for degree, vector in relations:
        column = [0]*len(shifts)
        for (slot, (u, v, w)), coefficient in zip(coordinates(shifts, degree), vector, strict=True):
            monomial = pow(point[0], u, prime)*pow(point[1], v, prime)*pow(point[2], w, prime)
            column[slot] = (column[slot]+monomial*coefficient) % prime
        columns.append(column)
    return column_matrix(columns, len(shifts), prime).rank()


def tate_parameters(prime, curve_a, curve_b, x, y):
    assert y and (y*y-x**3-curve_a*x-curve_b) % prime == 0
    slope = (3*x*x+curve_a)*pow(2*y, -1, prime) % prime
    a2 = (3*x-slope*slope) % prime
    scale = 2*y*pow(a2, -1, prime) % prime
    b, d = -a2*pow(scale, -2, prime) % prime, -2*slope*pow(scale, -1, prime) % prime
    assert b and DISCRIMINANT_FACTOR(b, d) % prime
    return b, d


def verify(prime, curve_a, curve_b, x, y, base, expected):
    b, d = tate_parameters(prime, curve_a, curve_b, x, y)
    forms = [{exponent: int(coefficient(b, d)) for exponent, coefficient in quadric.items()}
             for quadric in QUADRICS]
    row_shifts = [0]*(base+1)
    generators, relations = [], []
    first = (4*(base-2))//3
    for degree, counts in enumerate(expected, start=first):
        norm = norm_matrix(base, degree, forms)
        norm = nmod_mat(norm.rows, norm.cols, list(map(int, norm)), prime)
        rows = kernel(norm)
        earlier = products(generators, row_shifts, degree)
        rank, new_generators = extend_basis(earlier, rows, norm.ncols(), prime)
        assert rank == len(rows)
        generators.extend((degree, vector) for vector in new_generators)

        free_shifts = [shift for shift, _ in generators]
        images = products(generators, row_shifts, degree)
        syzygies = kernel(column_matrix(images, norm.ncols(), prime))
        assert all(not vector[i] for vector in syzygies for i, (slot, _) in
                   enumerate(coordinates(free_shifts, degree)) if free_shifts[slot] == degree)
        previous_relations = products(relations, free_shifts, degree)
        assert column_matrix(previous_relations, len(images), prime).rank() == len(previous_relations)
        rank, new_relations = extend_basis(previous_relations, syzygies, len(images), prime)
        assert rank == len(syzygies)
        relations.extend((degree, vector) for vector in new_relations)
        assert (len(new_generators), len(new_relations)) == counts
    assert any(relation_rank_at(free_shifts, relations, (1, *point), prime) == len(relations)
               for point in product(range(prime), repeat=2))
    print(f"Verified generator and syzygy bases over F{prime} in base degree {base}.")


if __name__ == "__main__":
    verify(7, 3, 1, 2, 1, 3, [(2, 0), (3, 0), (0, 2), (0, 0)])
    verify(7, 3, 1, 0, 1, 4, [(1, 0), (5, 0), (0, 2), (0, 1)])
    verify(7, 3, 1, 2, 1, 4, [(0, 0), (8, 0), (0, 5), (0, 0)])
    verify(7, 3, 1, 2, 1, 5, [(6, 0), (1, 1), (0, 3), (0, 0)])
    verify(17, 1, 15, 4, 7, 5, [(6, 0), (0, 0), (0, 3), (0, 0)])
    verify(17, 1, 15, 4, 7, 8, [(9, 0), (1, 1), (0, 6), (0, 0)])
