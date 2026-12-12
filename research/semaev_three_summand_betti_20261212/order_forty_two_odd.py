"""Verify low-residue odd-half paths for odd half-periods."""

from argparse import ArgumentParser
from collections import defaultdict
from functools import cache, reduce
from math import gcd, prod

from flint import fmpz_mpoly_ctx, fmpz_poly

from doubled_thirty_six import multiple
from level_remainder import vanishes
from order_forty_eight_interpolate import root_product_grid
from order_forty_two_jump import primitive_level


def odd_coefficient_bound(level, ordinate_square, weights, middle):
    def norm(polynomial, radius):
        return sum(sum(abs(int(value)) for value in coefficient.coeffs())*radius**power
                   for power, coefficient in enumerate(polynomial))

    radius = 1
    while norm(level[:-1], radius) > radius**(len(level)-1):
        radius *= 2
    ordinate_radius = 1
    square_norm = norm(ordinate_square, radius)
    while ordinate_radius**2 < square_norm:
        ordinate_radius *= 2

    def pair_norm(pair):
        return norm(pair[0], radius)+ordinate_radius*norm(pair[1], radius)

    path_bound = prod(max(scale, sum(map(pair_norm, pair))) for pair, scale in weights)
    return path_bound**2*sum(norm(part, radius) for part in middle)


def verify_interpolation(weights, middle, ordinate_square, level, residue, grid, root_bits=None, prefix=0):
    shard, shards, values = grid
    ring = level.context()

    def primitive_steps():
        # Keep the denominator factor of the second path value explicit.
        factor = (ring.constant(1), ring.constant(0))
        steps = []
        for numerator, denominator in weights:
            common = reduce(lambda u, v: u.gcd(v), denominator+factor, ring.constant(0))
            n0, n1 = numerator
            f0, f1 = (part//common for part in factor)
            adjusted = n0*f0+ordinate_square*n1*f1, n0*f1+n1*f0
            factor = tuple(part//common for part in denominator)
            steps.append((adjusted, factor))
        f0, f1 = factor
        return steps, (middle[0]*(f0**2-ordinate_square*f1**2), middle[1])

    def degree(polynomial):
        return max((i+j for (i, j), _ in polynomial.terms()), default=0)

    def pair_weight(pair):
        even, odd = pair
        return max(2*degree(even), 2*degree(odd)+5 if odd else 0)

    level_degree = level.degrees()[-1]
    leading = int(level[(0, level_degree)])
    assert degree(level) == level_degree and leading
    scale = abs(leading)
    ordinate_power = (ordinate_square.degrees()[-1]+1)//2

    def pack(polynomial, power, sign=1):
        # Substitute s=t/scale and clear denominators.
        coefficients = defaultdict(dict)
        for (a_degree, s_degree), coefficient in polynomial.terms():
            assert s_degree <= power
            coefficients[s_degree][a_degree] = int(coefficient)*sign*scale**(power-s_degree)
        packed = []
        for j in range(max(coefficients, default=-1)+1):
            terms = coefficients[j]
            packed.append(fmpz_poly([terms.get(i, 0) for i in range(max(terms, default=0)+1)]))
        return packed

    def pack_weight(weight):
        power = max(part.degrees()[-1]+i*ordinate_power
                    for pair in weight for i, part in enumerate(pair) if part)
        packed = tuple(tuple(pack(part, power-i*ordinate_power) for i, part in enumerate(pair))
                       for pair in weight)
        return packed, scale**power

    assert degree(ordinate_square) <= 5
    weights, middle = primitive_steps()
    first_degree, second_degree = 0, 0
    for numerator, denominator in weights:
        first_degree, second_degree = max(first_degree+pair_weight(denominator),
                                         second_degree+pair_weight(numerator)), first_degree
    bound = max(first_degree+degree(middle[1]), second_degree+degree(middle[0]))
    weights = list(map(pack_weight, weights))
    s = level.context().gens()[-1]
    monic = pack(level-leading*s**level_degree, level_degree-1, leading//scale)
    monic += [fmpz_poly()]*(level_degree-len(monic)) + [fmpz_poly([1])]
    # The scaled ordinate is Z=scale^ordinate_power*Y.
    ordinate_square = pack(ordinate_square, 2*ordinate_power)
    middle_power = max(polynomial.degrees()[-1] for polynomial in middle)
    middle = tuple(pack(polynomial, middle_power) for polynomial in middle)
    if root_bits is not None:
        coefficient_bound = odd_coefficient_bound(monic, ordinate_square, weights, middle)
        root_grid = root_product_grid(bound, coefficient_bound, root_bits, prefix)
        print(f"Coefficient bound below 2^{coefficient_bound.bit_length()}. Root-product grid size {len(root_grid)}.",
              flush=True)
        values = root_grid[shard::shards]
    if values is None:
        values = [(i+1)//2 * (1 if i % 2 else -1) for i in range(shard, bound+1, shards)]
    print(f"Odd-half residue {residue}: degree bound {bound}, checking {len(values)} values.", flush=True)

    for index, value in enumerate(values, start=1):
        def specialize(packed):
            return fmpz_poly([coefficient(value) for coefficient in packed])

        modulus, square = specialize(monic), specialize(ordinate_square)

        def norm(pair):
            even, odd = pair
            return (even**2-square*odd**2) % modulus

        zero, one = fmpz_poly(), fmpz_poly([1])
        first, second = (-one, zero), (one, zero)
        for (numerator, denominator), step_scale in weights:
            d0, d1 = map(specialize, denominator)
            n0, n1 = map(specialize, numerator)
            f0, f1 = first
            h0, h1 = second
            # Accumulate the two products in the ordinate basis before reducing.
            even = d0*f0+n0*h0
            odd_product = d1*f1+n1*h1
            mixed = (d0+d1)*(f0+f1)+(n0+n1)*(h0+h1)-even-odd_product
            first = (-(even+square*odd_product)) % modulus, -mixed % modulus
            second = step_scale*f0, step_scale*f1
            common = gcd(*(int(part.content()) for part in first+second))
            if common > 1:
                first, second = tuple(part//common for part in first), tuple(part//common for part in second)
        numerator, denominator = map(specialize, middle)
        assert not (denominator*norm(first)-numerator*norm(second)) % modulus, (residue, value)
        if index % 100 == 0:
            print(f"Checked {index} exact odd-half specializations.", flush=True)
    print(f"Verified all {len(values)} selected odd-half specializations in residue {residue}.", flush=True)


def verify(residues, half_period=21, level_polynomial=primitive_level, reduce_factors=False,
           grid=None, root_bits=None, prefix=0):
    assert half_period % 2
    order = 2*half_period
    ring = fmpz_mpoly_ctx.get(("a", "s"))
    a, s = ring.gens()
    one, zero = ring.constant(1), ring.constant(0)
    b = s*s
    marked_ordinate_square = 1+a+b
    ordinate_product_square = b*(a+2*s)*marked_ordinate_square

    def substitute_b(polynomial):
        assert all(s_degree == 0 for (s_degree, _, _), _ in polynomial.terms())
        return ring.from_dict({(i, 2*j): int(coefficient)
                               for (_, i, j), coefficient in polynomial.terms()})

    @cache
    def point(index):
        return tuple(tuple(substitute_b(polynomial) for polynomial in coordinate)
                     for coordinate in multiple(index))

    @cache
    def abscissa(index):
        index = min(index % order, -index % order)
        assert index != 0
        if index == half_period:
            return zero, one
        if index > half_period//2:
            numerator, denominator = point(half_period-index)[0]
            return b*denominator, numerator
        return point(index)[0]

    def multiply(left, right):
        # Work in the free rank-two algebra with basis 1 and the ordinate product.
        l0, l1 = left
        r0, r1 = right
        return l0*r0 + ordinate_product_square*l1*r1, l0*r1 + l1*r0

    def norm(value):
        even, odd = value
        return even**2 - ordinate_product_square*odd**2

    level = substitute_b(level_polynomial())
    for residue in residues:
        center_numerator, center_denominator = abscissa(2*residue+1)

        def weight(offset):
            if offset == 0:
                x_even, x_odd, x_denominator = s, zero, one
            else:
                (x_marked, x_marked_denominator), (rho, rho_denominator) = point(offset)
                # Use the curve equation before clearing denominators in the addition formula.
                x_square = x_marked*x_marked
                denominator_square = x_marked_denominator*x_marked_denominator
                x_even = s*rho_denominator*(x_square+2*(a+s)*x_marked*x_marked_denominator
                                           + b*denominator_square)
                x_odd = -2*rho*denominator_square
                x_denominator = rho_denominator*(s*x_marked_denominator-x_marked)**2
            doubled, doubled_denominator = abscissa(2*offset+half_period)
            above = doubled*center_denominator-doubled_denominator*center_numerator
            below = doubled-doubled_denominator
            numerator = ((x_even-x_denominator)*above, x_odd*above)
            denominator = ((x_even*center_denominator-x_denominator*center_numerator)*below,
                           x_odd*center_denominator*below)
            common = reduce(lambda left, right: left.gcd(right), numerator+denominator, zero)
            return tuple(entry//common for entry in numerator), tuple(entry//common for entry in denominator)

        weights = range((half_period-3)//2-residue, 0, -1)
        (middle_numerator, numerator_odd), (middle_denominator, denominator_odd) = weight(0)
        assert not numerator_odd and not denominator_odd
        if grid is not None:
            verify_interpolation(list(map(weight, weights)), (middle_numerator, middle_denominator),
                                 ordinate_product_square, level, residue, grid, root_bits, prefix)
            continue
        first, second = (-one, zero), (one, zero)
        for numerator, denominator in map(weight, weights):
            left, right = multiply(denominator, first), multiply(numerator, second)
            if reduce_factors:
                common = reduce(lambda u, v: u.gcd(v), left+right, zero)
                left, right = tuple(part//common for part in left), tuple(part//common for part in right)
            first, second = tuple(-x-y for x, y in zip(left, right)), left
        # Reflection reverses the weights and conjugates the ordinate product.
        # Split the path matching polynomial by the use of its middle edge.
        if reduce_factors:
            u, v = first, second
            products = ((1, (middle_denominator, u[0], u[0])),
                        (-1, (middle_denominator, ordinate_product_square, u[1], u[1])),
                        (-1, (middle_numerator, v[0], v[0])),
                        (1, (middle_numerator, ordinate_product_square, v[1], v[1])))
            assert vanishes(level, products), residue
        else:
            condition = middle_denominator*norm(first) - middle_numerator*norm(second)
            assert not condition % level, residue
        print(f"Verified the exact odd-half path in residue {residue}.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--residue", type=int, choices=(4, 5, 6), nargs="+", default=(6, 5, 4))
    verify(parser.parse_args().residue)
