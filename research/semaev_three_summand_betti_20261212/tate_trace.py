"""Certify transport trace regularity at every Tate cusp of a supplied level."""

from argparse import ArgumentParser
from functools import lru_cache
from math import gcd, prod

from flint import fmpz_poly
from sympy import Poly, cyclotomic_poly, factorint, symbols


def reduce_prime_power_block(digits, root_order, stride):
    degree = root_order-stride
    cyclic = digits[:root_order] + [0]*max(0, root_order-len(digits))
    for i, value in enumerate(digits[root_order:]):
        cyclic[i] += value
    # Phi_(p^k) has one term at each multiple of p^(k-1).
    for index in range(degree, root_order):
        value = cyclic[index]
        if value:
            for j in range(index-degree, degree, stride):
                cyclic[j] -= value
    return cyclic[:degree]


def trace_precisions(valuations, precision):
    """Back-propagate the precision required in each entry of the prefix product."""
    costs = [(0, precision+1), (precision+1, 0)]
    limits = []
    for numerator, denominator in reversed(valuations):
        limits.append(tuple(precision-costs[column][row] for row in range(2) for column in range(2)))
        denominator_shift = max(0, denominator-numerator)
        numerator_shift = max(0, numerator-denominator)
        costs = [(denominator_shift+min(top, bottom), numerator_shift+top) for top, bottom in costs]
    return reversed(limits)


def verify_level(level, shard=0, shards=1, selected=None, progress=False):
    last_residue = (level - 2) // 4 if level % 2 == 0 else level // 2
    residues = range(1, last_residue + 1) if selected is None else selected
    if not all(1 <= residue <= last_residue for residue in residues):
        raise ValueError(f"order {level} needs residues between 1 and {last_residue}")
    if not 0 <= shard < shards <= level//2+1:
        raise ValueError(f"invalid winding shard for order {level}")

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
        if precision < 0:
            return zero
        product = (left * right).truncate((precision + 1) * block)
        if block == 1:
            return product
        coefficients = product.coeffs()
        reduced = [0] * len(coefficients)
        if modulus == binomial_modulus:
            degree = modulus.degree()
            for offset in range(0, len(coefficients), block):
                inner = coefficients[offset:offset+degree]
                for i, value in enumerate(coefficients[offset+degree:offset+block]):
                    inner[i] -= value
                reduced[offset:offset+len(inner)] = inner
        elif prime_power_stride:
            degree = modulus.degree()
            for offset in range(0, len(coefficients), block):
                digits = coefficients[offset:offset+block]
                reduced[offset:offset+degree] = reduce_prime_power_block(
                    digits, root_order, prime_power_stride)
        else:
            for offset in range(0, len(coefficients), block):
                value = fmpz_poly(coefficients[offset:offset+block]) % modulus
                reduced[offset:offset+len(value)] = value.coeffs()
        return fmpz_poly(reduced)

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
    for winding in range(shard, level // 2 + 1, shards):
        alpha_exponent = 3 * winding
        # Galois conjugation and t -> zeta_(3N)^ell t act on the unit exponent
        # by k -> u*k + ell*winding, with u a unit modulo the level.
        winding_gcd = gcd(winding, level)
        root_powers = [power for prime, power in prime_powers if winding_gcd % prime == 0]
        root_order = prod(root_powers)
        modulus, roots = root_field(root_order)
        block = 2 * modulus.degree() - 1
        binomial_modulus = one+root**modulus.degree()
        prime_power_stride = root_order-modulus.degree() if len(root_powers) == 1 else 0
        abscissa.cache_clear()
        # At even level the weights agree for j, j+h and h-1-j, where h=N/2.
        for residue in residues:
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
            a00, a01, a10, a11 = one, zero, zero, one
            determinant_leading = one
            scalar_scale = 1
            for i, ((numerator_order, denominator_order), limits) in enumerate(
                zip(valuations, trace_precisions(valuations, precision))
            ):
                exponent = 1 - i * alpha_exponent
                x = abscissa(-i, exponent, abscissa_precision)
                doubled = abscissa(-2 * i, 2 * exponent, abscissa_precision)
                x_val, doubled_val = distance(exponent), distance(2 * exponent)
                x_alpha_order = min(x_val, alpha_distance)
                doubled_alpha_order = min(doubled_val, alpha_distance)
                x_alpha = subtract(x, alpha_x)[x_alpha_order:x_alpha_order+precision+1]
                doubled_alpha = subtract(doubled, alpha_x)[doubled_alpha_order:doubled_alpha_order+precision+1]
                if center_is_origin:
                    numerator, denominator = pack(x_alpha), pack(doubled_alpha)
                else:
                    x_center_order = min(x_val, center_distance)
                    doubled_center_order = min(doubled_val, center_distance)
                    x_center = subtract(x, center_x)[x_center_order:x_center_order+precision+1]
                    doubled_center = subtract(doubled, center_x)[doubled_center_order:doubled_center_order+precision+1]
                    numerator = series_product(pack(doubled_center), pack(x_alpha), precision)
                    denominator = series_product(pack(doubled_alpha), pack(x_center), precision)
                # Removing a common integer scales both rows equally.
                common = gcd(int(numerator.content()), int(denominator.content()))
                numerator, denominator = numerator // common, denominator // common
                numerator_leading, denominator_leading = numerator.truncate(block), denominator.truncate(block)
                assert numerator_leading and denominator_leading
                determinant_leading = field_product(determinant_leading, field_product(numerator_leading, denominator_leading))
                shift = min(numerator_order, denominator_order)
                numerator = numerator.left_shift((numerator_order-shift)*block)
                denominator = denominator.left_shift((denominator_order-shift)*block)
                p00, p01, p10, p11 = limits
                next_a10 = series_product(denominator, a00, max(p00, p10))
                next_a11 = series_product(denominator, a01, max(p01, p11))
                a00 = -next_a10.truncate(max(0, p00+1)*block)-series_product(numerator, a10, p00)
                a01 = -next_a11.truncate(max(0, p01+1)*block)-series_product(numerator, a11, p01)
                a10 = next_a10.truncate(max(0, p10+1)*block)
                a11 = next_a11.truncate(max(0, p11+1)*block)
                # Keep the exact scale removed from the product for the trace comparison.
                common_scale = gcd(*(int(poly.content()) for poly in (a00, a01, a10, a11)))
                if common_scale > 1:
                    a00, a01, a10, a11 = tuple(poly // common_scale for poly in (a00, a01, a10, a11))
                    scalar_scale *= common_scale
            trace = a00+a11
            trace_order = next(i//block for i, coefficient in enumerate(trace.coeffs()) if coefficient)
            trace_leading = trace.right_shift(trace_order*block).truncate(block)
            expected = 4 if level % 3 == 0 else 1
            assert 2 * trace_order == determinant_order
            assert scalar_scale**2 * field_product(trace_leading, trace_leading) == expected * determinant_leading
            checks += 1
        if progress:
            print(f"order {level} winding {winding} verified", flush=True)
    scope = f" in winding shard {shard}/{shards}" if shards > 1 else ""
    if selected is not None:
        scope += f" for residues {','.join(map(str, selected))}"
    print(f"order {level}: {checks} exact cyclotomic cusp and residue checks{scope}", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("levels", nargs="*", type=int, default=range(2, 31))
    parser.add_argument("--shard", type=int, default=0)
    parser.add_argument("--shards", type=int, default=1)
    parser.add_argument("--residues", type=int, nargs="+", help="check only these residue representatives")
    parser.add_argument("--progress", action="store_true", help="report each completed winding")
    args = parser.parse_args()
    for level in args.levels:
        verify_level(level, args.shard, args.shards, args.residues, args.progress)
