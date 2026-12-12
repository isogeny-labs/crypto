"""Certify transport trace regularity at every Tate cusp of a supplied level."""

from functools import lru_cache
from math import gcd, prod
from sys import argv

from flint import fmpz_poly
from sympy import Poly, cyclotomic_poly, factorint, symbols


def verify_level(level):
    variable = symbols("w")
    zero, one = fmpz_poly(), fmpz_poly([1])
    root = fmpz_poly([0, 1])
    prime_powers = [(int(prime), int(prime**power)) for prime, power in factorint(level).items()]
    period = 3 * level

    @lru_cache(maxsize=None)
    def root_field(root_order):
        cyclotomic = Poly(cyclotomic_poly(root_order, variable), variable)
        defining_polynomial = fmpz_poly([int(value) for value in reversed(cyclotomic.all_coeffs())])
        powers = [one]
        for _ in range(1, root_order):
            powers.append((powers[-1] * root) % defining_polynomial)
        return defining_polynomial, powers

    def field_product(left, right):
        return (left * right) % modulus

    def pack(series):
        if block == 1:
            return fmpz_poly([coefficient[0] for coefficient in series])
        # Leave enough room for multiplying field coefficients before reduction.
        result = [0] * (block * len(series))
        for i, coefficient in enumerate(series):
            offset = i * block
            result[offset:offset + len(coefficient)] = coefficient.coeffs()
        return fmpz_poly(result)

    def series_product(left, right, precision):
        packed = (pack(left[:precision+1]) * pack(right[:precision+1])).truncate((precision + 1) * block)
        coefficients = packed.coeffs()
        if block == 1:
            return [fmpz_poly([value]) for value in coefficients] + [zero]*(precision + 1-len(coefficients))
        return [fmpz_poly(coefficients[i * block:(i + 1) * block]) % modulus for i in range(precision + 1)]

    def add(left, right):
        return [a + b for a, b in zip(left, right)]

    def subtract(left, right):
        return [a - b for a, b in zip(left, right)]

    @lru_cache(maxsize=None)
    def abscissa(power, exponent, precision):
        """Tate x-series for root**power * t**exponent, scaled by root_order**2."""
        exponent %= period
        element = roots[power % root_order]
        result = [zero] * (precision + 1)
        if exponent == 0:
            assert element != one
            # (1-element) times this sum is the integer root_order.
            scaled_inverse = -sum((k * roots[(k*power) % root_order] for k in range(1, root_order)), zero)
            assert field_product(one-element, scaled_inverse) == root_order*one
            result[0] = field_product(element, field_product(scaled_inverse, scaled_inverse))
        sides = ((exponent, power), ((period - exponent) % period, -power))
        for first, leading_power in sides:
            for step in range(first or period, precision + 1, period):
                for k in range(1, precision // step + 1):
                    result[step * k] += (k*root_order**2) * roots[(k*leading_power) % root_order]
        return result

    def distance(exponent):
        return min(exponent % period, -exponent % period)

    checks = 0
    # Negating the marked point reverses the cycle and preserves its trace.
    for winding in range(level // 2 + 1):
        alpha_exponent = 3 * winding
        # Galois conjugation and t -> zeta_(3N)^ell t act on the unit exponent
        # by k -> u*k + ell*winding, with u a unit modulo the level.
        winding_gcd = gcd(winding, level)
        root_order = prod(power for prime, power in prime_powers if winding_gcd % prime == 0)
        modulus, roots = root_field(root_order)
        block = 2 * modulus.degree() - 1
        abscissa.cache_clear()
        # At even level the weights agree for j, j+h and h-1-j, where h=N/2.
        last_residue = (level - 2) // 4 if level % 2 == 0 else level // 2
        for residue in range(1, last_residue + 1):
            center_multiple = 2 * residue + 1
            if center_multiple % level in (1, level - 1):
                continue
            center_is_origin = center_multiple % level == 0
            alpha_distance = distance(alpha_exponent)
            center_distance = distance(center_multiple * alpha_exponent)
            valuations = []
            for i in range(level):
                exponent = 1 - i * alpha_exponent
                x_val, doubled_val = distance(exponent), distance(2 * exponent)
                # These are in different classes from the torsion abscissae.
                assert x_val % 3 and doubled_val % 3
                if center_is_origin:
                    numerator = min(x_val, alpha_distance)
                    denominator = min(doubled_val, alpha_distance)
                else:
                    numerator = min(doubled_val, center_distance) + min(x_val, alpha_distance)
                    denominator = min(doubled_val, alpha_distance) + min(x_val, center_distance)
                valuations.append((numerator, denominator))

            determinant_order = sum(abs(a - b) for a, b in valuations)
            precision = determinant_order // 2
            # Each abscissa difference has order at most half a period.
            abscissa_precision = precision + period // 2
            alpha_x = abscissa(1, alpha_exponent, abscissa_precision)
            center_x = None if center_is_origin else abscissa(
                center_multiple, center_multiple * alpha_exponent, abscissa_precision
            )
            identity = [one] + [zero] * precision
            blank = [zero] * (precision + 1)
            a00, a01, a10, a11 = identity, blank, blank, identity
            determinant_leading = one
            for i, (numerator_order, denominator_order) in enumerate(valuations):
                exponent = 1 - i * alpha_exponent
                x = abscissa(-i, exponent, abscissa_precision)
                doubled = abscissa(-2 * i, 2 * exponent, abscissa_precision)
                x_val, doubled_val = distance(exponent), distance(2 * exponent)
                x_alpha_order = min(x_val, alpha_distance)
                doubled_alpha_order = min(doubled_val, alpha_distance)
                x_alpha = subtract(x, alpha_x)[x_alpha_order:x_alpha_order+precision+1]
                doubled_alpha = subtract(doubled, alpha_x)[doubled_alpha_order:doubled_alpha_order+precision+1]
                if center_is_origin:
                    numerator, denominator = x_alpha, doubled_alpha
                else:
                    x_center_order = min(x_val, center_distance)
                    doubled_center_order = min(doubled_val, center_distance)
                    x_center = subtract(x, center_x)[x_center_order:x_center_order+precision+1]
                    doubled_center = subtract(doubled, center_x)[doubled_center_order:doubled_center_order+precision+1]
                    numerator = series_product(doubled_center, x_alpha, precision)
                    denominator = series_product(doubled_alpha, x_center, precision)
                assert numerator[0] and denominator[0]
                determinant_leading = field_product(determinant_leading, field_product(numerator[0], denominator[0]))
                shift = min(numerator_order, denominator_order)
                numerator = ([zero] * (numerator_order-shift) + numerator)[:precision+1]
                denominator = ([zero] * (denominator_order-shift) + denominator)[:precision+1]
                a00, a01, a10, a11 = (
                    [-a-b for a, b in zip(series_product(denominator, a00, precision), series_product(numerator, a10, precision))],
                    [-a-b for a, b in zip(series_product(denominator, a01, precision), series_product(numerator, a11, precision))],
                    series_product(denominator, a00, precision),
                    series_product(denominator, a01, precision),
                )
            trace = add(a00, a11)
            trace_order = next(i for i, coefficient in enumerate(trace) if coefficient)
            expected = 4 if level % 3 == 0 else 1
            assert 2 * trace_order == determinant_order
            assert field_product(trace[trace_order], trace[trace_order]) == expected * determinant_leading
            checks += 1
    print(f"order {level}: {checks} exact cyclotomic cusp and residue checks", flush=True)


if __name__ == "__main__":
    for level in (map(int, argv[1:]) if len(argv) > 1 else range(2, 31)):
        verify_level(level)
