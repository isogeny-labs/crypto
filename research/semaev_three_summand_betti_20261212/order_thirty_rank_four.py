"""Verify cancellation of all residue-four transport poles at doubled order thirty."""

from functools import cache

from flint import fmpz_mpoly_ctx, nmod_poly

from fourth_square import division_value, primitive_level


def verify_path_identities():
    ring = fmpz_mpoly_ctx.get(("a", "s", "y"))
    a, s, y = ring.gens()
    b = s*s
    g = 1+a+b
    zero, one = ring.constant(0), ring.constant(1)
    y_square = b*(a+2*s)*g

    def reduce_ordinate(polynomial):
        if not polynomial or polynomial.degrees()[2] <= 1:
            return polynomial
        return sum((ring.from_dict({(int(i), int(j), int(k) % 2): int(c)}) * y_square**(int(k)//2)
                    for (i, j, k), c in polynomial.terms()), zero)

    def fraction(numerator, denominator=one):
        numerator = reduce_ordinate(numerator)
        common = numerator.gcd(denominator)
        return numerator//common, denominator//common

    def add(left, right):
        return fraction(left[0]*right[1]+left[1]*right[0], left[1]*right[1])

    def subtract(left, right):
        return fraction(left[0]*right[1]-left[1]*right[0], left[1]*right[1])

    def multiply(left, right):
        return fraction(left[0]*right[0], left[1]*right[1])

    def divide(left, right):
        return fraction(left[0]*right[1], left[1]*right[0])

    def square(value):
        return multiply(value, value)

    def constant(value):
        return value*one, one

    @cache
    def multiple(index):
        # The second coordinate is divided by the ordinate of alpha.
        if index == 1:
            return constant(1), constant(1)
        x, v = multiple(index//2)
        numerator = add(add(multiply(constant(3), square(x)), multiply(constant(2*a), x)), constant(b))
        slope = divide(numerator, multiply(constant(2*g), v))
        u = subtract(subtract(multiply(constant(g), square(slope)), constant(a)),
                     multiply(constant(2), x))
        w = subtract(multiply(slope, subtract(x, u)), v)
        if index % 2:
            slope = divide(subtract(w, constant(1)), subtract(u, constant(1)))
            next_x = subtract(subtract(multiply(constant(g), square(slope)), constant(a+1)), u)
            return next_x, subtract(multiply(slope, subtract(u, next_x)), w)
        return u, w

    n5, d5 = multiple(5)[0]
    order_condition, _ = fraction(n5**4-6*b*n5*n5*d5*d5-4*a*b*n5*d5**3-3*b*b*d5**4, d5**4)
    excluded = 4*a*b+3*b*b+6*b-1
    assert not (order_condition % excluded)
    level = order_condition//excluded
    assert level.degrees() == (24, 96, 0)
    center = divide(constant(b), multiple(6)[0])

    def weight(abscissa, double_x):
        ratio = divide(subtract(abscissa, constant(1)), subtract(abscissa, center))
        if double_x is not None:
            ratio = multiply(ratio, divide(subtract(double_x, center), subtract(double_x, constant(1))))
        return ratio

    def path(weights, first, second):
        for numerator, denominator in weights:
            first, second = reduce_ordinate(-denominator*first-numerator*second), reduce_ordinate(denominator*first)
            common = first.gcd(second)
            first, second = first//common, second//common
        return first, second

    # Along the exterior origin path the weights are symmetric about index 15.
    weights = (weight(divide(constant(b), multiple(15-i)[0]), multiple(30-2*i)[0])
               for i in range(10, 15))
    first, second = path(weights, one, zero)
    n15, d15 = weight(constant(0), None)
    assert not ((d15*first*first-n15*second*second) % level)

    def halfpoint_weight(offset):
        if offset == 0:
            return weight(constant(s), constant(0))
        x, ordinate = multiple(abs(offset))
        if offset < 0:
            ordinate = multiply(constant(-1), ordinate)
        numerator = subtract(add(constant(b*(a+2*s)), multiply(constant(g), square(ordinate))),
                             multiply(constant(2*y), ordinate))
        point_x = subtract(subtract(divide(numerator, square(subtract(constant(s), x))),
                                    constant(a+s)), x)
        return weight(point_x, divide(constant(b), multiple(2*abs(offset))[0]))

    first, _ = path((halfpoint_weight(k) for k in (2, 1, 0, -1, -2)), -one, one)
    assert not (first % level)
    print("Verified the origin and odd-branch path cancellations at doubled order thirty.")


def verify_initial_ranks_on_tate_line():
    numerator = division_value(60)*division_value(10)*division_value(6)*division_value(4)
    denominator = division_value(30)*division_value(20)*division_value(12)*division_value(2)
    primitive, remainder = divmod(numerator, denominator)
    assert primitive and not remainder
    power = next(i for i, value in enumerate(primitive.coeffs()) if value)
    assert power == 768
    prime = 65537
    level = nmod_poly([int(c) % prime for c in primitive.coeffs()[power:]], prime)
    b = nmod_poly([0, 1], prime)
    excluded = b*(16*b-27)
    for order in (12, 24, 36, 48):
        excluded *= nmod_poly([int(c) % prime for c in primitive_level(order).coeffs()], prime)
    assert level.degree() == 96 and level.gcd(excluded).degree() == 0
    print("Verified order-sixty targets on the Tate line with no third or fourth defect.")


if __name__ == "__main__":
    verify_path_identities()
    verify_initial_ranks_on_tate_line()
