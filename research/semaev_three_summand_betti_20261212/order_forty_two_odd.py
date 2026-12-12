"""Verify low-residue odd-half paths for odd half-periods."""

from argparse import ArgumentParser
from functools import cache
from functools import reduce

from flint import fmpz_mpoly_ctx

from doubled_thirty_six import multiple
from level_remainder import vanishes
from order_forty_two_jump import primitive_level


def verify(residues, half_period=21, level_polynomial=primitive_level, reduce_factors=False):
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
                # The ordinate of the translating point is rho times the marked ordinate.
                slope_denominator = rho_denominator**2*(s*x_marked_denominator-x_marked)**2
                slope_even = b*(a+2*s)*rho_denominator**2 + marked_ordinate_square*rho**2
                x_even = (slope_even*x_marked_denominator**3
                          - ((a+s)*x_marked_denominator+x_marked)*slope_denominator)
                x_odd = -2*rho*rho_denominator*x_marked_denominator**3
                x_denominator = slope_denominator*x_marked_denominator
            doubled, doubled_denominator = abscissa(2*offset+half_period)
            above = doubled*center_denominator-doubled_denominator*center_numerator
            below = doubled-doubled_denominator
            numerator = ((x_even-x_denominator)*above, x_odd*above)
            denominator = ((x_even*center_denominator-x_denominator*center_numerator)*below,
                           x_odd*center_denominator*below)
            common = reduce(lambda left, right: left.gcd(right), numerator+denominator, zero)
            return tuple(entry//common for entry in numerator), tuple(entry//common for entry in denominator)

        first, second = (-one, zero), (one, zero)
        for offset in range((half_period-3)//2-residue, 0, -1):
            numerator, denominator = weight(offset)
            left, right = multiply(denominator, first), multiply(numerator, second)
            first, second = tuple(-x-y for x, y in zip(left, right)), left
        # Reflection reverses the weights and conjugates the ordinate product.
        # Split the path matching polynomial by the use of its middle edge.
        (middle_numerator, numerator_odd), (middle_denominator, denominator_odd) = weight(0)
        assert not numerator_odd and not denominator_odd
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
