"""Check square defects at marked Tate targets over finite fields."""

from argparse import ArgumentParser
from functools import cache

import numpy as np
from flint import fmpz_mod_poly_ctx, fq_default_ctx, fq_default_poly_ctx, nmod, nmod_mat
from scipy.sparse import csr_matrix
from sympy import factorint, isprime

import fourth_square
from first_square import DISCRIMINANT_FACTOR
from order_twenty_four import order_forty_eight_factor
from residue_one import A as TATE_B, EllipticFunction
from second_square import tate_add
from third_square import residual_matrix, sparse_evaluator, square_rows
from transport import curve_add


def order_sixty_factor():
    point = EllipticFunction(0), EllipticFunction(-TATE_B, 0, 2)
    twice = tate_add(point, point)
    third = tate_add(twice, point)
    fifth = tate_add(third, twice)
    tenth = tate_add(fifth, fifth)
    fifteenth = tate_add(tenth, fifth)
    ordinate = tate_add(fifteenth, fifteenth)[1]
    content, factors = ordinate.even.factor()
    assert abs(int(content)) == 1
    candidates = [f for f, exponent in factors if f.degrees() == (96, 144, 0) and exponent == 1]
    assert len(candidates) == 1
    return [(int(i), int(j), int(c)) for (i, j, _), c in candidates[0].terms()]


def short_tate_model(b, d):
    # Convert the marked Tate point to short Weierstrass coordinates.
    a2 = d*d/4-b
    a4 = d*b/2
    x = a2/3
    curve_a = a4-a2*x
    curve_b = b*b/4-a4*x+2*x**3
    return curve_a, curve_b, (x, -b/2)


def has_target_order(b, d, order):
    curve_a, _, point = short_tate_model(b, d)

    @cache
    def multiple(n):
        if n == 1:
            return point
        half = multiple(n//2)
        doubled = curve_add(half, half, curve_a)
        return curve_add(doubled, point, curve_a) if n % 2 else doubled

    return multiple(order) is None and all(multiple(order//divisor) is not None
                                           for divisor in order_prime_divisors(order))


@cache
def order_prime_divisors(order):
    return tuple(factorint(order))


def marked_tate_parameters(prime, order):
    field = [nmod(i, prime) for i in range(prime)]
    return [(b, d) for b in range(1, prime) for d in range(prime)
            if DISCRIMINANT_FACTOR(b, d) % prime and has_target_order(field[b], field[d], order)]


def fourth_prime_field_sweep(matrix, primes, order):
    rows = [[[((int(b), int(d)), int(coefficient)) for (b, d), coefficient in entry.terms()]
             for entry in row] for row in matrix]
    size = len(matrix)
    for prime in primes:
        marked = marked_tate_parameters(prime, order)
        evaluate = sparse_evaluator(rows, prime)
        defects = 0
        for b, d in marked:
            reduced = evaluate(b, d)
            if not reduced.det():
                defects += 1
                print(f"Fourth defect {size-reduced.rank()} at p={prime}, b={b}, d={d}.", flush=True)
        print(f"F{prime}: {defects} fourth defects among {len(marked)} order-{order} Tate points.", flush=True)


def sweep(matrix, primes, orders, record_defects=False):
    factor_functions = {48: order_forty_eight_factor, 60: order_sixty_factor}
    factors = [factor_functions[order]() if order in factor_functions else None for order in orders]
    terms = [[[(tuple(map(int, e)), int(c)) for e, c in entry.terms()] for entry in row] for row in matrix]
    size = len(matrix)
    exponents = sorted({e for row in terms for entry in row for e, _ in entry})
    locations = {e: i for i, e in enumerate(exponents)}
    b_indices = np.array([i for i, _ in exponents])
    d_indices = np.array([j for _, j in exponents])
    entries = [entry for row in terms for entry in row]
    coefficients = [c for entry in entries for _, c in entry]
    indices = [locations[e] for entry in entries for e, _ in entry]
    offsets = np.cumsum([0]+[len(entry) for entry in entries])
    degrees = [max(i for i, _, _ in factor) if factor else 0 for factor in factors]
    max_b = int(b_indices.max())
    level_d_degree = max((j for factor in factors if factor for _, j, _ in factor), default=0)
    max_d = max(int(d_indices.max()), level_d_degree)

    for prime in primes:
        assert prime > 5 and isprime(prime)
        assert max(2, max(map(len, entries)))*(prime-1)**2 < 2**63
        nonsquare = next(v for v in range(2, prime) if pow(v, (prime-1)//2, prime) != 1)
        field = fq_default_ctx(modulus=fmpz_mod_poly_ctx(prime)([-nonsquare, 0, 1]), var="z")
        polynomial = fq_default_poly_ctx(field)
        zero, one = field(0), field(1)
        coefficients_mod = np.array([c % prime for c in coefficients], dtype=np.int64)
        evaluator = csr_matrix((coefficients_mod, np.array(indices), offsets),
                               shape=(size*size, len(exponents)))

        def powers(value, degree):
            result = [one]
            for _ in range(degree):
                result.append(result[-1]*value)
            return result

        elements = [field([u, v]) for u in range(prime) for v in range(prime)]
        counts = [0]*len(orders)
        defects = [0]*len(orders)
        for d in elements:
            d_powers = powers(d, max_d)
            d_terms = np.array([q.to_list() for q in d_powers], dtype=np.int64)[d_indices]
            x0, x1 = d_terms.T
            for level, factor in enumerate(factors):
                if factor:
                    values = [zero]*(degrees[level]+1)
                    for i, j, coefficient in factor:
                        values[i] += field(coefficient % prime)*d_powers[j]
                    candidates = [b for b, _ in polynomial(values).roots()]
                else:
                    candidates = elements
                for b in candidates:
                    discriminant = 16*b*b-8*b*d*d-36*b*d-27*b+d**4+d**3
                    if b == zero or discriminant == zero:
                        continue
                    exact_order = has_target_order(b, d, orders[level])
                    if factor:
                        assert exact_order
                    elif not exact_order:
                        continue
                    b_terms = np.array([q.to_list() for q in powers(b, max_b)],
                                       dtype=np.int64)[b_indices]
                    y0, y1 = b_terms.T
                    even = (evaluator @ ((x0*y0+nonsquare*(x1*y1 % prime)) % prime) % prime).reshape(size, size)
                    odd = (evaluator @ ((x0*y1+x1*y0) % prime) % prime).reshape(size, size)
                    # Restrict scalars from F_p[z]/(z^2-nonsquare) to F_p.
                    restricted = np.block([[even, nonsquare*odd % prime], [odd, even]])
                    reduced = nmod_mat(restricted.tolist(), prime)
                    if not reduced.det():
                        assert record_defects, (prime, level, b, d)
                        nullity, remainder = divmod(2*size-reduced.rank(), 2)
                        assert nullity and not remainder
                        defects[level] += 1
                        print(f"Fourth defect {nullity} at p={prime}, b={b}, d={d}.", flush=True)
                    counts[level] += 1
        summary = ", ".join(f"{count} order-{order} targets" for count, order in zip(counts, orders))
        print(f"F_{prime}^2: {summary}.", flush=True)
        if record_defects:
            print(f"F_{prime}^2: {defects[0]} fourth defects at order {orders[0]}.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("prime", type=int, nargs="+")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--fourth", action="store_true", help="check the fourth defect at order 60")
    modes.add_argument("--fourth-order-96", action="store_true", help="check the fourth defect at order 96")
    modes.add_argument("--fourth-order", type=int, help="check the fourth defect at the given marked order")
    parser.add_argument("--prime-field", action="store_true", help="check fourth defects over the prime fields")
    args = parser.parse_args()
    order = 96 if args.fourth_order_96 else args.fourth_order
    if order is not None and order <= 3:
        parser.error("marked target order must exceed three")
    if args.prime_field and not (args.fourth or order is not None):
        parser.error("--prime-field requires a fourth-defect mode")
    if args.prime_field and any(prime <= 3 or not isprime(prime) for prime in args.prime):
        parser.error("require primes above three")
    if args.fourth or order is not None:
        matrix = fourth_square.square_rows(fourth_square.residual_matrix())
        if args.prime_field:
            fourth_prime_field_sweep(matrix, args.prime, order if order is not None else 60)
        else:
            sweep(matrix, args.prime, (order if order is not None else 60,), record_defects=order is not None)
    else:
        sweep(square_rows(residual_matrix()), args.prime, (48, 60))
