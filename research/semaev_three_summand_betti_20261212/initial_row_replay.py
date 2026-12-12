"""Verify square-map ranks using only the first three norm row entries."""

from argparse import ArgumentParser

import numpy as np
from flint import nmod, nmod_mat
from sympy import isprime

from endpoint import exponent_sum, terms
from first_square import DISCRIMINANT_FACTOR, QUADRICS
from quadratic_sweep import has_target_order
from resolution_witness import column_matrix, kernel, products, tate_parameters


def initial_kernel(prime, b, d, base, degree):
    initial = terms(degree)
    count = len(initial)
    raised = terms(degree+2)
    index = {term: i for i, term in enumerate(raised)}
    assert set(QUADRICS[3]) == {(2, 0, 0)} and QUADRICS[3][2, 0, 0](b, d) == 1
    assert sum(map(len, QUADRICS[:3]))*(prime-1)**2 < 2**63
    multipliers = [[(int(value(b, d)) % prime,
                     [index[exponent_sum(term, monomial)] for term in initial])
                    for monomial, value in quadric.items()] for quadric in QUADRICS[:3]]
    remainder_size = len(raised)-count
    assert raised[remainder_size:] == [exponent_sum(term, (2, 0, 0)) for term in initial]

    basis = np.eye(3*count, dtype=np.int64)
    previous = np.split(basis, 3)
    remainders = []
    for _ in range(base-2):
        coefficients = np.zeros((len(raised), 3*count), dtype=np.int64)
        for entry, multiplier in zip(previous, multipliers):
            for value, destinations in multiplier:
                coefficients[destinations] -= value*entry
        coefficients %= prime
        # The norm equation requires a zero remainder when divided by u^2.
        remainders.append(coefficients[:remainder_size].copy())
        previous = [previous[1], previous[2], coefficients[remainder_size:]]
    return kernel(nmod_mat(np.vstack(remainders).tolist(), prime))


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


def sweep(prime, order, bases):
    field = [nmod(i, prime) for i in range(prime)]
    marked = [(b, d) for b in range(1, prime) for d in range(prime)
              if DISCRIMINANT_FACTOR(b, d) % prime and has_target_order(field[b], field[d], order)]
    print(f"F{prime}: {len(marked)} marked order-{order} points on the Tate chart.", flush=True)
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
    args = parser.parse_args()
    if args.sweep:
        if len(args.sweep) < 3:
            parser.error("supply a prime, a marked order, and at least one base degree")
        prime, order, *bases = args.sweep
        if prime <= 3 or not isprime(prime) or order <= 3 or any(base < 5 or (base-2) % 3 for base in bases):
            parser.error("require a prime above three, a marked order above three, and slope-one base degrees")
        sweep(prime, order, list(dict.fromkeys(bases)))
    else:
        verify(7, 3, 1, 2, 1, 5, 1)
        verify(17, 1, 15, 4, 7, 5, 0)
        verify(17, 1, 15, 4, 7, 8, 1)
        if args.large:
            verify(107, 1, 0, 2, 44, 23, 0)
            verify(83, 1, 18, 7, 6, 26, 1)
            verify(107, 1, 0, 2, 44, 26, 0)
