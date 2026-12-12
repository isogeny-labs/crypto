"""Verify two universal cubic-multiplier solutions of the residue-one recurrence."""

from flint import fmpz_mpoly_ctx

RING = fmpz_mpoly_ctx.get(("a", "b", "x"))
A, B, X = RING.gens()
ZERO = RING.constant(0)
CURVE = X**3 + A*X**2 + B*X + 1


class EllipticFunction:
    """Represent (even + y * odd) / denominator with y² = CURVE."""

    def __init__(self, even=0, odd=0, denominator=1):
        even, odd, denominator = even + ZERO, odd + ZERO, denominator + ZERO
        assert denominator
        common = even.gcd(odd).gcd(denominator)
        if denominator.leading_coefficient() < 0:
            common = -common
        self.even = even // common
        self.odd = odd // common
        self.denominator = denominator // common

    def __add__(self, other):
        if not isinstance(other, EllipticFunction):
            other = EllipticFunction(other)
        common = self.denominator.gcd(other.denominator)
        left = self.denominator // common
        right = other.denominator // common
        return EllipticFunction(
            self.even * right + other.even * left,
            self.odd * right + other.odd * left,
            self.denominator * right,
        )

    __radd__ = __add__

    def __neg__(self):
        return EllipticFunction(-self.even, -self.odd, self.denominator)

    def __sub__(self, other):
        return self + -other

    def __mul__(self, other):
        if not isinstance(other, EllipticFunction):
            other = EllipticFunction(other)
        return EllipticFunction(
            self.even * other.even + CURVE * self.odd * other.odd,
            self.even * other.odd + self.odd * other.even,
            self.denominator * other.denominator,
        )

    __rmul__ = __mul__

    def __truediv__(self, other):
        return self * EllipticFunction(
            other.even * other.denominator,
            -other.odd * other.denominator,
            other.even**2 - CURVE * other.odd**2,
        )

    def __bool__(self):
        return bool(self.even) or bool(self.odd)

    def __eq__(self, other):
        return not (self - other)


def tangent(point):
    x, y = point
    return (3*x*x + 2*EllipticFunction(A)*x + EllipticFunction(B)) / (2*y)


def add(left, right):
    x, y = left
    u, v = right
    slope = tangent(left) if x == u else (y - v) / (x - u)
    out_x = slope*slope - x - u - EllipticFunction(A)
    return out_x, slope*(x - out_x) - y


def negate(point):
    return point[0], -point[1]


def line(point, center):
    x, y = point
    u, v = center
    if x == u:
        assert not (y + v)
        return tangent(point)
    return (y + v) / (x - u)


def leading_coefficient_in_x(polynomial):
    degree = polynomial.degrees()[2]
    return RING.from_dict({(a, b, 0): value for (a, b, x), value in polynomial.terms() if x == degree})


def verify():
    alpha = EllipticFunction(0), EllipticFunction(1)
    alpha2 = add(alpha, alpha)
    alpha3 = add(alpha2, alpha)

    def raw(point):
        first = line(point, alpha)
        second = line(point, alpha2)
        doubled = line(add(point, point), negate(alpha)) + tangent(point)
        return -second, doubled - first - second

    constant_u, constant_v = raw(negate(alpha2))
    scale = 4*A - B**2
    ordinate = 4*A*B - B**3 - 8
    assert constant_u == EllipticFunction(16*A**2 - 16*A*B**2 + 3*B**4 + 16*B, 0, 4*ordinate)
    assert constant_v == EllipticFunction(scale**2, 0, 4*ordinate)

    def functions(point):
        u, v = raw(point)
        return u - constant_u, v - constant_v

    point = EllipticFunction(X), EllipticFunction(0, 1)
    doubled_x, _ = add(point, point)
    q = (doubled_x - alpha3[0]) * point[0] / (doubled_x * (point[0] - alpha3[0]))
    u, v = functions(point)
    before_u, before_v = functions(add(point, negate(alpha)))
    after_u, after_v = functions(add(point, alpha))

    # Coefficients of 1 and zeta after reducing zeta² to -1 - zeta.
    assert not (u - before_v + q*(after_v - after_u))
    assert not (v + before_u - before_v - q*after_u)

    # The determinant of the two solution columns divided by zeta - zeta².
    wronskian = (u - v)*after_u + v*after_v
    determinant_degree = wronskian.denominator.degrees()[2]
    assert wronskian.even.degrees()[2] == determinant_degree
    assert 2*wronskian.odd.degrees()[2] + 3 < 2*determinant_degree
    even_leading = EllipticFunction(leading_coefficient_in_x(wronskian.even))
    denominator_leading = EllipticFunction(leading_coefficient_in_x(wronskian.denominator))
    x2, y2 = alpha2
    assert even_leading / denominator_leading == -x2*x2*x2*x2*alpha3[1] / (4*y2*y2)
    # The leading denominator remains nonzero at all levels N > 4.
    assert denominator_leading.even == -64*scale**2*ordinate**2
    print("Verified residue-one recurrence and determinant at the origin")


if __name__ == "__main__":
    verify()
