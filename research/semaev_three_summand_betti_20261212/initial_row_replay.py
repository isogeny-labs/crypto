"""Verify square-map ranks using only the first three norm row entries."""

from argparse import ArgumentParser

import numpy as np
from flint import fmpz_mod_ctx, fmpz_mod_mat, nmod_mat
from sympy import isprime

from endpoint import exponent_sum, terms
from first_square import QUADRICS
from quadratic_sweep import marked_tate_parameters
from resolution_witness import column_matrix, kernel, products, tate_parameters


def packed_arithmetic(prime, quadrics):
    return sum(map(len, quadrics[:3]))*(prime-1)**2 < 2**63


def residue_kernel(rows, prime, packed):
    if packed:
        return kernel(nmod_mat(rows, prime))
    matrix = fmpz_mod_mat(rows, fmpz_mod_ctx(prime))
    reduced, rank = matrix.rref()
    pivots = [next(j for j in range(matrix.ncols()) if reduced[i, j]) for i in range(rank)]
    basis = []
    for free in sorted(set(range(matrix.ncols()))-set(pivots)):
        column = [0]*matrix.ncols()
        column[free] = 1
        for i, pivot in enumerate(pivots):
            column[pivot] = -int(reduced[i, free]) % prime
        basis.append(column)
    return basis


def initial_kernel(prime, quadrics, base, degree):
    initial = terms(degree)
    count = len(initial)
    raised = terms(degree+2)
    index = {term: i for i, term in enumerate(raised)}
    assert quadrics[3] == {(2, 0, 0): 1}
    packed = packed_arithmetic(prime, quadrics)
    dtype = np.int64 if packed else object
    multipliers = [[(value % prime, [index[exponent_sum(term, monomial)] for term in initial])
                    for monomial, value in quadric.items()] for quadric in quadrics[:3]]
    remainder_size = len(raised)-count
    assert raised[remainder_size:] == [exponent_sum(term, (2, 0, 0)) for term in initial]

    basis = np.eye(3*count, dtype=dtype)
    previous = np.split(basis, 3)
    remainders = []
    for _ in range(base-2):
        coefficients = np.zeros((len(raised), 3*count), dtype=dtype)
        for entry, multiplier in zip(previous, multipliers):
            for value, destinations in multiplier:
                coefficients[destinations] -= value*entry
        coefficients %= prime
        # The norm equation requires a zero remainder when divided by u^2.
        remainders.append(coefficients[:remainder_size].copy())
        previous = [previous[1], previous[2], coefficients[remainder_size:]]
    return residue_kernel(np.vstack(remainders).tolist(), prime, packed)


def square_rank_from_quadrics(prime, quadrics, base):
    assert base >= 5 and (base-2) % 3 == 0
    degree = 4*((base-2)//3)
    basis = initial_kernel(prime, quadrics, base, degree)
    assert len(basis) == base+1
    shifts = [0, 0, 0]
    graded_basis = [(degree, vector) for vector in basis]
    image = products(graded_basis, shifts, degree+1)
    if packed_arithmetic(prime, quadrics):
        rank = column_matrix(image, 3*len(terms(degree+1)), prime).rank()
    else:
        rank = fmpz_mod_mat([list(row) for row in zip(*image)], fmpz_mod_ctx(prime)).rank()
    return rank, len(image)


def square_rank(prime, b, d, base):
    quadrics = [{term: int(value(b, d)) for term, value in quadric.items()} for quadric in QUADRICS]
    return square_rank_from_quadrics(prime, quadrics, base)


def verify(prime, curve_a, curve_b, x, y, base, expected_defect):
    b, d = tate_parameters(prime, curve_a, curve_b, x, y)
    rank, size = square_rank(prime, b, d, base)
    assert size-rank == expected_defect
    print(f"F{prime}, base degree {base}: square rank {rank}/{size}.", flush=True)


def sweep(prime, order, bases, window=None):
    marked = marked_tate_parameters(prime, order)
    print(f"F{prime}: {len(marked)} marked order-{order} points on the Tate chart.", flush=True)
    if window is not None:
        start, count = window
        end = start + count
        if start < 0 or count < 1 or end > len(marked):
            raise ValueError("require a nonempty window within the marked point list")
        marked = marked[start:end]
        print(f"Checking zero-based marked point indices [{start}, {end}).", flush=True)
    counts = {base: 0 for base in bases}
    for index, (b, d) in enumerate(marked, start=1):
        for base in bases:
            rank, size = square_rank(prime, b, d, base)
            if rank < size:
                counts[base] += 1
                print(f"Defect {size-rank} in base degree {base} at (b,d)=({b},{d}).", flush=True)
        if index % 25 == 0:
            print(f"Checked {index} of {len(marked)} marked points.", flush=True)
    for base, count in counts.items():
        print(f"Base degree {base}: {count} defects among {len(marked)} marked points.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--large", action="store_true", help="include the base-degree-23 and 26 fixtures")
    modes.add_argument("--sweep", type=int, nargs="+", metavar="N",
                       help="enumerate one prime, one marked order, and the selected base degrees")
    parser.add_argument("--window", type=int, nargs=2, metavar=("START", "COUNT"),
                        help="check a contiguous window of the marked point list in a sweep")
    args = parser.parse_args()
    if args.window is not None and args.sweep is None:
        parser.error("a marked point window requires --sweep")
    if args.sweep:
        if len(args.sweep) < 3:
            parser.error("supply a prime, a marked order, and at least one base degree")
        prime, order, *bases = args.sweep
        if prime <= 3 or not isprime(prime) or order <= 3 or any(base < 5 or (base-2) % 3 for base in bases):
            parser.error("require a prime above three, a marked order above three, and slope-one base degrees")
        try:
            sweep(prime, order, list(dict.fromkeys(bases)), window=args.window)
        except ValueError as error:
            parser.error(str(error))
    else:
        verify(7, 3, 1, 2, 1, 5, 1)
        verify(17, 1, 15, 4, 7, 5, 0)
        verify(17, 1, 15, 4, 7, 8, 1)
        if args.large:
            verify(107, 1, 0, 2, 44, 23, 0)
            verify(83, 1, 18, 7, 6, 26, 1)
            verify(107, 1, 0, 2, 44, 26, 0)
