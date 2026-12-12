"""Verify square-map ranks using only the first three norm row entries."""

from argparse import ArgumentParser

from flint import nmod_mat, nmod_mpoly_ctx

from endpoint import exponent_sum, terms
from first_square import QUADRICS
from resolution_witness import column_matrix, kernel, products, tate_parameters


def initial_kernel(prime, b, d, base, degree):
    ring = nmod_mpoly_ctx.get(("u", "v", "w"), modulus=prime)
    u, _, _ = ring.gens()
    zero, one = ring.constant(0), ring.constant(1)
    q0, q1, q2, q3 = (ring.from_dict({term: int(value(b, d)) % prime for term, value in quadric.items()})
                      for quadric in QUADRICS)
    assert q3 == u**2
    initial = terms(degree)
    count = len(initial)
    rows = []
    left, center, right = (one, zero, zero), (zero, u**2, zero), (zero, zero, u**4)
    for slot in range(3, base+1):
        # Work with u^(2*slot) times each row entry, then impose divisibility.
        next_row = tuple(-q0*u**4*a-q1*u**2*b_term-q2*c for a, b_term, c in zip(left, center, right))
        constraints = {}
        for component, polynomial in enumerate(next_row):
            for term, value in polynomial.terms():
                if term[0] >= 2*slot:
                    continue
                for i, monomial in enumerate(initial):
                    if term[0]+monomial[0] >= 2*slot:
                        break
                    output = exponent_sum(term, monomial)
                    if output not in constraints:
                        constraints[output] = [0]*(3*count)
                    constraints[output][component*count+i] = int(value)
        rows.extend(constraints.values())
        left, center, right = center, right, next_row
    matrix = nmod_mat(rows, prime) if rows else nmod_mat(0, 3*count, prime)
    return kernel(matrix)


def square_rank(prime, b, d, base):
    assert base >= 5 and (base-2) % 3 == 0
    degree = 4*((base-2)//3)
    basis = initial_kernel(prime, b, d, base, degree)
    assert len(basis) == base+1
    shifts = [0, 0, 0]
    graded_basis = [(degree, vector) for vector in basis]
    image = products(graded_basis, shifts, degree+1)
    rank = column_matrix(image, 3*len(terms(degree+1)), prime).rank()
    return rank, len(image)


def verify(prime, curve_a, curve_b, x, y, base, expected_defect):
    b, d = tate_parameters(prime, curve_a, curve_b, x, y)
    rank, size = square_rank(prime, b, d, base)
    assert size-rank == expected_defect
    print(f"F{prime}, base degree {base}: square rank {rank}/{size}.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--large", action="store_true", help="include the base-degree-23 and 26 fixtures")
    args = parser.parse_args()
    verify(7, 3, 1, 2, 1, 5, 1)
    verify(17, 1, 15, 4, 7, 5, 0)
    verify(17, 1, 15, 4, 7, 8, 1)
    if args.large:
        verify(107, 1, 0, 2, 44, 23, 0)
        verify(83, 1, 18, 7, 6, 26, 1)
        verify(107, 1, 0, 2, 44, 26, 0)
