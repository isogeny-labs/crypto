"""Exact product-sum divisibility by a level with constant leading coefficient."""

from flint import fmpz_mpoly_ctx


def vanishes(level, products):
    """Reduce each factor before multiplication, using a monic integral level."""
    products = [(sign, factors) for sign, factors in products if all(factors)]
    if not products:
        return True

    names = level.context().names()
    ring = fmpz_mpoly_ctx.get((names[-1], *names[:-1]))
    degree = level.degrees()[-1]
    leading = int(level[(0,)*(len(names)-1) + (degree,)])
    assert leading
    scale = abs(leading)

    def rescale(polynomial, power, leading_sign=1):
        # Substitute t/scale for the last variable, then clear denominators.
        terms = {}
        for (*other, last), coefficient in polynomial.terms():
            if last > power:
                assert last == power+1 and coefficient == leading and not any(other)
                value = 1
            else:
                value = int(coefficient)*leading_sign*scale**(power-last)
            terms[(last, *other)] = value
        return ring.from_dict(terms)

    monic_level = rescale(level, degree-1, leading//scale)
    common_degree = max(sum(factor.degrees()[-1] for factor in factors)
                        for _, factors in products)
    remainders = {}
    total = ring.constant(0)
    for sign, factors in products:
        factor_degree = sum(factor.degrees()[-1] for factor in factors)
        product = ring.constant(sign*scale**(common_degree-factor_degree))
        for factor in factors:
            key = id(factor)
            if key not in remainders:
                remainders[key] = rescale(factor, factor.degrees()[-1]) % monic_level
            product = (product*remainders[key]) % monic_level
        total += product
    return not total
