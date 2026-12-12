"""Check the third square defect on order-48 and order-60 targets over quadratic fields."""

from argparse import ArgumentParser

import numpy as np
from flint import fmpz_mod_poly_ctx, fq_default_ctx, fq_default_poly_ctx, nmod_mat
from scipy.sparse import csr_matrix
from sympy import isprime

import fourth_square
from order_twenty_four import order_forty_eight_factor
from residue_one import A as TATE_B, EllipticFunction
from second_square import tate_add
from third_square import residual_matrix, square_rows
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


def check_target_order(b, d, order):
    # Convert the marked Tate point to short Weierstrass coordinates.
    a2 = d*d/4-b
    a4 = d*b/2
    x = a2/3
    curve_a = a4-a2*x
    point = x, -b/2

    def multiple(n):
        if n == 1:
            return point
        half = multiple(n//2)
        doubled = curve_add(half, half, curve_a)
        return curve_add(doubled, point, curve_a) if n % 2 else doubled

    assert multiple(order) is None
    for divisor in ((2, 3) if order == 48 else (2, 3, 5)):
        assert multiple(order//divisor) is not None


def sweep(matrix, primes, fourth=False):
    orders = (60,) if fourth else (48, 60)
    factors = [order_sixty_factor() if order == 60 else order_forty_eight_factor() for order in orders]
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
    degrees = [max(i for i, _, _ in factor) for factor in factors]

    for prime in primes:
        assert prime > 5 and isprime(prime)
        assert max(2, max(map(len, entries)))*(prime-1)**2 < 2**63
        nonsquare = next(v for v in range(2, prime) if pow(v, (prime-1)//2, prime) != 1)
        field = fq_default_ctx(modulus=fmpz_mod_poly_ctx(prime)([-nonsquare, 0, 1]), var="z")
        polynomial = fq_default_poly_ctx(field)
        coefficients_mod = np.array([c % prime for c in coefficients], dtype=np.int64)
        evaluator = csr_matrix((coefficients_mod, np.array(indices), offsets),
                               shape=(size*size, len(exponents)))

        def powers(value, degree):
            result = [field(1)]
            for _ in range(degree):
                result.append(result[-1]*value)
            return result

        counts = [0 for _ in orders]
        for u in range(prime):
            for v in range(prime):
                d = field([u, v])
                d_powers = powers(d, 144)
                d_terms = np.array([q.to_list() for q in d_powers], dtype=np.int64)[d_indices]
                x0, x1 = d_terms.T
                for level, factor in enumerate(factors):
                    values = [field(0) for _ in range(degrees[level]+1)]
                    for i, j, coefficient in factor:
                        values[i] += field(coefficient % prime)*d_powers[j]
                    for b, _ in polynomial(values).roots():
                        discriminant = 16*b*b-8*b*d*d-36*b*d-27*b+d**4+d**3
                        if b == field(0) or discriminant == field(0):
                            continue
                        check_target_order(b, d, orders[level])
                        b_terms = np.array([q.to_list() for q in powers(b, int(b_indices.max()))],
                                           dtype=np.int64)[b_indices]
                        y0, y1 = b_terms.T
                        even = (evaluator @ ((x0*y0+nonsquare*(x1*y1 % prime)) % prime) % prime).reshape(size, size)
                        odd = (evaluator @ ((x0*y1+x1*y0) % prime) % prime).reshape(size, size)
                        # Restrict scalars from F_p[z]/(z^2-nonsquare) to F_p.
                        restricted = np.block([[even, nonsquare*odd % prime], [odd, even]])
                        assert nmod_mat(restricted.tolist(), prime).det() != 0, (prime, level, b, d)
                        counts[level] += 1
        summary = ", ".join(f"{count} order-{order} targets" for count, order in zip(counts, orders))
        print(f"F_{prime}^2: {summary}.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("prime", type=int, nargs="+")
    parser.add_argument("--fourth", action="store_true", help="check the fourth defect at order 60")
    args = parser.parse_args()
    matrix = (fourth_square.square_rows(fourth_square.residual_matrix()) if args.fourth
              else square_rows(residual_matrix()))
    sweep(matrix, args.prime, args.fourth)
