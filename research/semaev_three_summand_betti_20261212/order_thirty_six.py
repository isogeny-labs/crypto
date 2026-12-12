"""Certify the order-36 third square defect and the rank-one branch signs."""

from argparse import ArgumentParser

import numpy as np
from flint import fmpz_mod_poly_ctx, fq_default_ctx, fq_default_poly_ctx, nmod_mpoly_ctx
from scipy.optimize import linear_sum_assignment
from sympy import isprime

import transport
from second_square import TATE_B, TATE_D, EllipticFunction, tate_add
from third_square import (
    RING, ZERO, admissible_points, interpolate_witness, lift_witness, residual_matrix, sparse_evaluator,
)

PRIME = 131071
LIFT_PRIMES = (
    65537, 23004013, 23005013, 23006021, 23007011, 23008003, 23009023,
    23010017, 23011031, 23012047, 23013007, 23014003, 23015011,
    61000001, 61001033, 61002023, 61003027, 61004039, 61005001,
    61006009, 61007027, 61008001, 61009031, 61010021, 61011053,
)
INTEGRAL_SCALE = (
    270375834297612323013806977558747297239013217201029727227503639914639505425118705317314839834862279709440361721286780
)


def order_thirty_six_factor():
    b, d = TATE_B, TATE_D
    point = EllipticFunction(0), EllipticFunction(-b, 0, 2)
    twice = tate_add(point, point)
    third = tate_add(twice, point)
    sixth = tate_add(third, third)
    ninth = tate_add(sixth, third)
    ordinate = tate_add(ninth, ninth)[1]
    factors = ordinate.even.factor()[1]
    candidates = [p for p, power in factors if p.degrees()[0] == 36 and power == 1]
    assert len(candidates) == 1
    factor = candidates[0]
    assert factor.degrees()[2] == 0
    sixfold = EllipticFunction(2*(b - d*d - 3*d - 2)**3)*sixth[1] / EllipticFunction(d + 1)
    assert EllipticFunction(ordinate.even) == EllipticFunction((d + 1)*factor)*sixfold
    return [(int(i), int(j), int(value)) for (i, j, _), value in factor.terms()]


def maximal_minor_weight(rows):
    # Pad by weight-zero dummy columns so any full minor is a full matching.
    row_count, column_count = len(rows), len(rows[0])
    weights = [[max((2*i + j for (i, j), _ in terms), default=-1000) for terms in row]
               + [0]*(row_count - column_count) for row in rows]
    _, assignment = linear_sum_assignment(np.array(weights), maximize=True)
    column_weights = [0]*row_count
    for _ in range(row_count):
        for i, pivot in enumerate(assignment):
            for j, weight in enumerate(weights[i]):
                candidate = column_weights[pivot] + weight - weights[i][pivot]
                column_weights[j] = max(column_weights[j], candidate)
    row_weights = [weights[i][pivot] - column_weights[pivot] for i, pivot in enumerate(assignment)]
    shift = column_weights[column_count]
    assert all(weight == shift for weight in column_weights[column_count:])
    row_weights = [weight + shift for weight in row_weights]
    column_weights = [weight - shift for weight in column_weights[:column_count]]
    assert min(row_weights) >= 0
    assert all(row_weights[i] + column_weights[j] >= weights[i][j]
               for i in range(row_count) for j in range(column_count))
    return sum(row_weights) + sum(column_weights)


def verify():
    matrix = residual_matrix()
    rows = [[[(tuple(map(int, exponents)), int(value)) for exponents, value in entry.terms()]
             for entry in row] for row in matrix]
    curve_terms = order_thirty_six_factor()
    ring = nmod_mpoly_ctx.get(("b", "d"), PRIME)
    curve = ring.from_dict({(i, j): value % PRIME for i, j, value in curve_terms})
    assert curve.degrees()[0] == 36
    assert all(j == 0 for i, j, _ in curve_terms if i == 36)
    assert max(2*i + j for i, j, _ in curve_terms) == 72
    factors = curve.factor()[1]
    assert len(factors) == 1 and factors[0][1] == 1

    # The resultant with any full minor has d-degree at most 36 times its weight.
    weight_bound = maximal_minor_weight(rows)
    assert weight_bound == 1342
    required = 36*weight_bound + 1
    evaluate = sparse_evaluator(rows, PRIME)
    count, previous_d = 0, None
    for b, d in admissible_points(curve_terms, PRIME):
        if d == previous_d:
            continue
        assert evaluate(b, d).rank() < len(rows[0]), (b, d)
        previous_d = d
        count += 1
        if count == required:
            print(f"Verified rank drop at {count} distinct parameter values in characteristic {PRIME}")
            return
    raise ValueError("too few admissible fibers for the resultant bound")


def verify_middle_branch():
    prime, curve_a, curve_b, constant = 29, 1, 28, 5
    transport.P, transport.CURVE_A = prime, curve_a
    transport.CURVE_B, transport.MODULUS_CONSTANT = curve_b, constant
    F = transport.F
    F.inverse.cache_clear()
    transport.R = (F(1), F(1))
    extension = fq_default_ctx(modulus=fmpz_mod_poly_ctx(prime)([constant, 1, 0, 0, 1]), var="v")
    polynomial_ring = fq_default_poly_ctx(extension)
    x = polynomial_ring.gen()
    cubic = x**3 + curve_a*x + curve_b
    target = transport.R
    alpha = transport.add(target, target)
    subgroup = {transport.multiple(i, alpha) for i in range(18)}
    assert len(subgroup) == 18 and transport.multiple(18, alpha) is transport.O
    branch = F(26, 15, 27, 27), F(0)
    assert branch not in subgroup
    assert branch[0]*branch[0]*branch[0] + curve_a*branch[0] + curve_b == 0

    def as_transport(value):
        return F(*map(int, value.to_list()))

    cycle = []
    for i in range(18):
        difference = transport.add(branch, transport.multiple(-i, alpha))
        end = transport.add(target, transport.negate(difference))
        end_x = extension(list(end[0].coefficients))
        quartic = x**4 - 2*curve_a*x*x - 8*curve_b*x + curve_a**2 - 4*cubic*end_x
        halves = []
        for coordinate, _ in quartic.roots():
            y = (coordinate**3 + curve_a*coordinate + curve_b).sqrt()
            for ordinate in (y, -y):
                half = as_transport(coordinate), as_transport(ordinate)
                if transport.add(half, half) == end:
                    halves.append(half)
        assert len(set(halves)) == 4
        cycle.append((difference, end, halves))

    identity = ((F(1), F(0)), (F(0), F(1)))
    for residue, sign in ((3, 1), (4, 1), (5, 1), (12, -1), (13, -1), (14, -1)):
        assert transport.valid_frames(residue, cycle)
        steps = [transport.transport(residue, difference, halves) for difference, _, halves in cycle]
        matrix = identity
        for step in steps:
            matrix = transport.compose(step, matrix)
        (a, b), (c, d) = matrix
        assert matrix != identity and a+d == 2 and a*d-b*c == 1
        vector = (b, 1-a) if a != 1 or b != 0 else (d-1, -c)
        assert vector != (F(0), F(0))
        assert (a*vector[0] + b*vector[1], c*vector[0] + d*vector[1]) == vector
        m0, m1 = steps[0][1][0], steps[0][0][1]
        assert m0*m1 == 1
        assert (m1*vector[1], m0*vector[0]) == tuple(sign*entry for entry in vector)
    print("Verified all six rank-one reflection signs at the order-18 branch")


def verify_scalar_fiber():
    prime = 29
    field = fq_default_ctx(modulus=fmpz_mod_poly_ctx(prime)([27, 2, 0, 1]), var="z")
    zero, one = field(0), field(1)
    curve_a, curve_b = one, field(28)

    def add(left, right):
        if left is None or right is None:
            return right if left is None else left
        x, y = left
        u, v = right
        if x == u and y == -v:
            return None
        slope = (3*x*x+curve_a)/(2*y) if x == u else (v-y)/(u-x)
        out_x = slope*slope-x-u
        return out_x, slope*(x-out_x)-y

    target = one, one
    alpha = add(target, target)
    subgroup = [None]
    for _ in range(18):
        subgroup.append(add(subgroup[-1], alpha))
    assert subgroup[-1] is None and all(point is not None for point in subgroup[1:-1])
    point = field([20, 14, 23]), field([21, 13, 24])
    x, y = point
    assert y*y == x*x*x+curve_a*x+curve_b
    assert add(point, point) not in subgroup

    x_alpha, x_center = alpha[0], subgroup[7][0]
    inverse_alpha = alpha[0], -alpha[1]
    identity = ((one, zero), (zero, one))
    product = identity
    difference = point
    for _ in range(18):
        x = difference[0]
        twice_x = add(difference, difference)[0]
        numerator = (twice_x-x_center)*(x-x_alpha)
        denominator = (twice_x-x_alpha)*(x-x_center)
        assert numerator != zero and denominator != zero
        step = ((-one, -numerator/denominator), (one, zero))
        product = transport.compose(step, product)
        difference = add(difference, inverse_alpha)
    assert difference == point and product == identity
    print("Verified identity transport at a regular residue-three fiber in characteristic 29.")


def verify_interpolation(prime):
    if prime <= 3 or not isprime(prime):
        raise ValueError("interpolation requires a prime greater than three")
    level = RING.from_dict({(i, j): value for i, j, value in order_thirty_six_factor()})
    rows = [[[(tuple(map(int, exponents)), int(value)) for exponents, value in entry.terms()]
             for entry in row] for row in residual_matrix()]
    interpolate_witness(rows, level, prime, weight_bound=85, canonical=True)
    print(f"Verified a nonzero weight-85 kernel vector modulo the order-36 factor in characteristic {prime}")


def verify_integer_witness(polynomials, level, witness):
    assert any(witness) and all(not value or value.degrees()[0] < 36 for value in witness)
    assert all(not (sum((entry*value for entry, value in zip(row, witness)), ZERO) % level)
               for row in polynomials)
    print("Verified the integer third-square kernel vector modulo the order-36 factor.")


def verify_integer_interpolation():
    level = RING.from_dict({(i, j): value for i, j, value in order_thirty_six_factor()})
    polynomials = residual_matrix()
    rows = [[[(tuple(map(int, exponents)), int(value)) for exponents, value in entry.terms()]
             for entry in row] for row in polynomials]
    images = ((prime, interpolate_witness(rows, level, prime, weight_bound=85, canonical=True))
              for prime in LIFT_PRIMES)
    witness = lift_witness(images, INTEGRAL_SCALE, (0, 0))
    verify_integer_witness(polynomials, level, witness)


def emit_order_eighteen_fixtures(prime):
    if prime <= 3 or not isprime(prime):
        raise ValueError("fixture enumeration requires a prime greater than three")
    inverse_two, inverse_three = pow(2, -1, prime), pow(3, -1, prime)
    for b, d in admissible_points(order_thirty_six_factor(), prime, first_d=0):
        # Complete the square and translate the abscissa to short Weierstrass form.
        a2 = d*d*inverse_two**2 - b
        a4 = d*b*inverse_two
        a6 = b*b*inverse_two**2
        x = a2*inverse_three
        y = -b*inverse_two
        a = a4 - a2*x
        curve_b = a6 - a4*x + 2*x**3
        for degree in (11, 14, 17):
            print(prime, a % prime, curve_b % prime, x % prime, y % prime, degree, sep=",")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--branch-only", action="store_true")
    mode.add_argument("--interpolate", type=int, metavar="PRIME")
    mode.add_argument("--fixtures", type=int, metavar="PRIME")
    mode.add_argument("--integer", action="store_true", help="reconstruct and verify the integer witness")
    mode.add_argument("--scalar-fiber", action="store_true", help="verify the regular rank jump in residue three")
    args = parser.parse_args()
    if args.interpolate is not None:
        verify_interpolation(args.interpolate)
    elif args.fixtures is not None:
        emit_order_eighteen_fixtures(args.fixtures)
    elif args.integer:
        verify_integer_interpolation()
    elif args.scalar_fiber:
        verify_scalar_fiber()
    else:
        verify_middle_branch()
        if not args.branch_only:
            verify_scalar_fiber()
            verify()
