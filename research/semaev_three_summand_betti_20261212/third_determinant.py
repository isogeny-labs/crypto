"""Verify the third-square determinant on Tate lines or a modular grid."""

from argparse import ArgumentParser
from concurrent.futures import ThreadPoolExecutor, as_completed
from math import gcd, isqrt, prod
from pathlib import Path
from subprocess import PIPE, STDOUT, run
from tempfile import TemporaryDirectory

from flint import fmpz_mat, fmpz_poly, nmod_mat, nmod_mpoly_ctx
from scipy.optimize import linear_sum_assignment
from sympy import isprime, prevprime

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


def candidate_factors():
    order_thirty_six = RING.from_dict({(i, j): value for i, j, value in order_thirty_six_factor()})
    return DISCRIMINANT_FACTOR, ORDER_TWELVE_FACTOR, order_twenty_four_factor(), order_thirty_six


def coefficient_difference_bound(matrix):
    discriminant, *levels = candidate_factors()
    factors = [(discriminant, 56)] + [(level, 1) for level in levels]
    return determinant_difference_bound(matrix, (421, 228), factors)


def determinant_difference_bound(matrix, scale_powers, factors):
    def coefficient_norm(polynomial):
        return sum(abs(int(value)) for _, value in polynomial.terms())

    def hadamard(norms):
        return prod(isqrt(sum(value**2 for value in vector)) + 1 for vector in norms)

    def balanced_hadamard(norms):
        # The weights only select positive column scales. The bound below is integral.
        weights = [[value.bit_length()-1 for value in row] for row in norms]
        _, column_weights = determinant_degree_bounds(weights, lambda weight: weight)
        scales = [2**(max(column_weights)-weight) for weight in column_weights]
        scaled = [[value*scale for value, scale in zip(row, scales)] for row in norms]
        return hadamard(scaled)//prod(scales)

    def determinant_content_order(prime):
        valuations = []
        for row in matrix:
            row_orders = []
            for entry in row:
                if not entry:
                    row_orders.append(None)
                    continue
                value = abs(int(entry.content()))
                order = 0
                while value % prime == 0:
                    value //= prime
                    order += 1
                row_orders.append(order)
            valuations.append(row_orders)
        max_order = max(order for row in valuations for order in row if order is not None)
        # Any determinant term has total order at least this dual matching bound.
        weights = [[max_order-order if order is not None else -1 for order in row] for row in valuations]
        rows, columns = determinant_degree_bounds(weights, lambda weight: weight)
        return len(matrix)*max_order-sum(rows)-sum(columns)

    norms = [[coefficient_norm(entry) for entry in row] for row in matrix]
    determinant_bound = min(balanced_hadamard(norms), balanced_hadamard(list(zip(*norms))))
    two_power, three_power = scale_powers
    candidate_bound = 2**two_power * 3**three_power * prod(
        coefficient_norm(factor)**power for factor, power in factors)
    two_order = min(two_power, determinant_content_order(2))
    three_order = min(three_power, determinant_content_order(3))
    content = 2**two_order * 3**three_order
    return (determinant_bound+candidate_bound)//content, (two_order, three_order)


def crt_primes(bound):
    prime = 2**61
    modulus = 1
    while modulus <= 2*bound:
        prime = int(prevprime(prime))
        assert 2**61-prime <= 2**25
        yield prime
        modulus *= prime


def export_native_input(matrix, destination=None):
    assert len(matrix) == 107 and all(len(row) == 107 for row in matrix)
    for polynomial in [entry for row in matrix for entry in row] + list(candidate_factors()):
        terms = list(polynomial.terms())
        print(len(terms), *(value for (i, j), coefficient in terms for value in (i, j, coefficient)),
              file=destination)


def verify_integer_crt(matrix, executable, jobs):
    verify_degree_bounds(matrix, candidate_factors())
    bound, _ = coefficient_difference_bound(matrix)
    primes = list(crt_primes(bound))
    executable = executable.resolve(strict=True)
    modulus = 1
    with TemporaryDirectory(prefix="semaev-third-crt-") as directory:
        matrix_path = Path(directory) / "matrix.txt"
        with matrix_path.open("w") as destination:
            export_native_input(matrix, destination)

        def verify_prime(prime):
            with matrix_path.open() as source:
                result = run([str(executable), str(prime), "0", "1"], stdin=source,
                             stdout=PIPE, stderr=STDOUT, text=True)
            expected = f"Prime {prime} shard 0/1 passed: 990 valuations, 51799 determinant evaluations"
            lines = result.stdout.splitlines()
            if result.returncode != 0 or not lines or lines[-1] != expected:
                raise RuntimeError(f"Native replay failed for {prime}\n{result.stdout}")
            return prime

        with ThreadPoolExecutor(max_workers=jobs) as workers:
            checks = [workers.submit(verify_prime, prime) for prime in primes]
            try:
                for count, check in enumerate(as_completed(checks), start=1):
                    prime = check.result()
                    modulus *= prime
                    print(f"Verified prime {prime} ({count}/{len(primes)})", flush=True)
            except BaseException:
                for check in checks:
                    check.cancel()
                raise
    assert modulus > 2*bound
    print(f"Verified the integer determinant identity with a {modulus.bit_length()}-bit modulus.")


def verify(matrix, b_one=False):
    evaluate_line = specialize_b_one if b_one else specialize
    matrix = [[evaluate_line(entry) for entry in row] for row in matrix]
    bound = determinant_degree_bound(matrix)
    assert bound == (989 if b_one else 561)
    discriminant, *levels = candidate_factors()
    expected = (
        2**421 * 3**228 * evaluate_line(RING.gen(0))**379
        * evaluate_line(discriminant)**56 * prod(evaluate_line(factor) for factor in levels)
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


def modular_matrix_evaluator(matrix, prime):
    terms = [
        [[((int(i), int(j)), int(value)) for (i, j), value in entry.terms()] for entry in row]
        for row in matrix
    ]
    if max(len(entry) for row in terms for entry in row)*(prime-1)**2 < 2**63:
        return sparse_evaluator(terms, prime)
    modular_ring = nmod_mpoly_ctx.get(("b", "d"), prime)
    modular_matrix = [[modular_ring.from_dict(dict(entry)) for entry in row] for row in terms]

    def evaluate(b, d):
        return nmod_mat([[int(entry(b, d)) if entry else 0 for entry in row]
                         for row in modular_matrix], prime)

    return evaluate


def weighted_degree(polynomial, b_weight, d_weight):
    return max((b_weight*i + d_weight*j for (i, j), _ in polynomial.terms()), default=-1)


def verify_degree_bounds(matrix, factors):
    weights = ((1, 0), (0, 1), (2, 1))
    bounds = tuple(determinant_degree_bound(matrix, lambda entry: weighted_degree(entry, *w)) for w in weights)
    assert bounds == (565, 989, 1220)
    for (b_weight, d_weight), bound in zip(weights, bounds):
        degree = (379*b_weight + 56*weighted_degree(factors[0], b_weight, d_weight)
                  + sum(weighted_degree(factor, b_weight, d_weight) for factor in factors[1:]))
        assert degree <= bound
    return bounds


def verify_modular_grid(matrix, shard, shards, prime=65537):
    factors = candidate_factors()
    b_bound, d_bound, total_bound = verify_degree_bounds(matrix, factors)
    evaluate = modular_matrix_evaluator(matrix, prime)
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
    print(f"Verified {count} points modulo {prime} in grid shard {shard} of {shards}.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--b-one", action="store_true", help="verify the b=1 parameter line")
    modes.add_argument("--modular-grid", action="store_true", help="verify the full identity modulo a prime")
    modes.add_argument("--coefficient-bound", action="store_true", help="bound the integer coefficient difference")
    modes.add_argument("--export-native", action="store_true", help="write the integer native replay input")
    modes.add_argument("--crt-primes", action="store_true", help="list primes sufficient for integer reconstruction")
    modes.add_argument("--verify-crt", type=Path, metavar="NATIVE_VERIFIER",
                       help="replay the integer proof with the compiled native verifier")
    parser.add_argument("--prime", type=int, default=65537)
    parser.add_argument("--shard", type=int, default=0)
    parser.add_argument("--shards", type=int, default=1)
    parser.add_argument("--jobs", type=int, default=1, help="concurrent prime checks for --verify-crt")
    args = parser.parse_args()
    if not 0 <= args.shard < args.shards:
        parser.error("require 0 <= shard < shards")
    if args.jobs < 1:
        parser.error("require jobs >= 1")
    if args.modular_grid and not (989 < args.prime < 2**63 and isprime(args.prime)):
        parser.error("require a prime strictly between 989 and 2**63")
    matrix = square_rows(residual_matrix())
    if args.modular_grid:
        verify_modular_grid(matrix, args.shard, args.shards, args.prime)
    elif args.coefficient_bound:
        bound, (two_order, three_order) = coefficient_difference_bound(matrix)
        print(f"After dividing by 2^{two_order} * 3^{three_order}, "
              f"each coefficient difference has absolute value below 2^{bound.bit_length()}.")
    elif args.export_native:
        export_native_input(matrix)
    elif args.crt_primes:
        bound, _ = coefficient_difference_bound(matrix)
        print(*crt_primes(bound), sep="\n")
    elif args.verify_crt:
        verify_integer_crt(matrix, args.verify_crt, args.jobs)
    else:
        verify(matrix, args.b_one)
