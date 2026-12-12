"""Verify the residue-two cubic-multiplier solution in the elliptic function field."""

from residue_one import A, B, X, EllipticFunction, add, leading_coefficient_in_x, line, negate

ZERO, ONE = EllipticFunction(), EllipticFunction(1)
HALFPOINT_POLYNOMIAL = (
    EllipticFunction(B**2 - 4*A), EllipticFunction(-8), EllipticFunction(-2*B), ZERO, ONE,
)
BASIS = tuple(tuple(EllipticFunction(int(i == j)) for i in range(4)) for j in range(4))


def halfpoint_product(left, right):
    coefficients = [ZERO] * 7
    for i, left_value in enumerate(left):
        for j, right_value in enumerate(right):
            coefficients[i + j] += left_value * right_value
    for i in range(6, 3, -1):
        for j in range(4):
            coefficients[i - 4 + j] -= coefficients[i] * HALFPOINT_POLYNOMIAL[j]
    return coefficients[:4]


def halfpoint_inverse(element):
    columns = [halfpoint_product(element, vector) for vector in BASIS]
    rows = [list(row) + [EllipticFunction(int(i == 0))] for i, row in enumerate(zip(*columns))]
    for k in range(4):
        pivot = next(j for j in range(k, 4) if rows[j][k])
        rows[k], rows[pivot] = rows[pivot], rows[k]
        lead = rows[k][k]
        rows[k] = [value / lead for value in rows[k]]
        for j, row in enumerate(rows):
            if j != k and row[k]:
                scale = row[k]
                rows[j] = [value - scale * entry for value, entry in zip(row, rows[k])]
    return [row[-1] for row in rows]


def halfpoint_trace(element):
    # Newton sums for 1, u, u^2, u^3 over the four halves of -alpha.
    powers = (EllipticFunction(4), ZERO, EllipticFunction(4*B), EllipticFunction(24))
    return sum((value*power for value, power in zip(element, powers)), ZERO)


def weighted_lines(point, weight):
    x, y = point
    b = EllipticFunction(B)
    # (K(x) - K(u))/(x - u), with K the quartic for the halfpoint abscissae.
    difference = (x*x*x - 2*b*x - 8, x*x - 2*b, x, ONE)
    weighted_difference = halfpoint_product(weight, difference)
    ordinate = (ONE, b / EllipticFunction(2), ZERO, EllipticFunction(-1, 0, 2))
    numerator = y*halfpoint_trace(weighted_difference) + halfpoint_trace(
        halfpoint_product(weighted_difference, ordinate)
    )
    return numerator / (x*x*x*x - 2*b*x*x - 8*x + HALFPOINT_POLYNOMIAL[0])


def pole_amplitudes(alpha2, alpha3, alpha6):
    # The witness is scaled to residue 1 at the origin. The five entries
    # are the amplitude at 3*alpha and the four coefficients of S(u).
    d = 4*A - B**2
    t = B*d
    z = d**3
    h = t - 8
    p0 = z**2 + (256 - 32*t)*z + 128*t**3 - 3072*t**2 + 24576*t - 65536
    p1 = z**2 + (2*t**2 - 80*t + 512)*z + 512*t**2 - 8192*t + 32768
    p2 = z - 32*t + 256
    p3 = (
        z**3 + (768 - 96*t)*z**2 + (-128*t**3 + 6144*t**2 - 73728*t + 262144)*z
        - 512*t**5 + 24576*t**4 - 491520*t**3 + 4980736*t**2 - 25165824*t + 50331648
    )
    p4 = (
        z**3 + (1024 - 128*t)*z**2 + (5120*t**2 - 81920*t + 327680)*z
        - 512*t**5 + 24576*t**4 - 524288*t**3 + 5767168*t**2 - 31457280*t + 67108864
    )
    d_times_p6 = z**2 + (256 - 4*t**2)*z - 16*t**4 + 512*t**3 - 5120*t**2 + 16384*t
    p8 = z**2 + (512 - 64*t)*z - 128*t**3 + 4096*t**2 - 40960*t + 131072
    assert EllipticFunction(p2) == EllipticFunction(4*d**2)*(alpha3[0] - alpha2[0])
    assert EllipticFunction(p3) == EllipticFunction(-4*d**8)*alpha3[1]*alpha3[1]*(alpha6[0] - alpha3[0])
    denominator = p3*p2**2
    return (
        EllipticFunction(2*p0*p1, 0, p2*p3),
        (
            EllipticFunction(-p1*p4, 0, denominator),
            EllipticFunction(128*h*d_times_p6*p1, 0, d*denominator),
            EllipticFunction(-256*d*p1*h**4, 0, denominator),
            EllipticFunction(-8*h*p8*p1, 0, denominator),
        ),
    )


def verify():
    alpha = ZERO, ONE
    alpha2 = add(alpha, alpha)
    alpha3 = add(alpha2, alpha)
    alpha4 = add(alpha3, alpha)
    alpha5 = add(alpha4, alpha)
    x3, x5 = alpha3[0], alpha5[0]
    alpha6 = add(alpha3, alpha3)
    x6 = alpha6[0]
    q3 = (x6 - x5)*x3 / (x6*(x3 - x5))
    amplitude, weight = pole_amplitudes(alpha2, alpha3, alpha6)

    # At H with [2]H = -alpha, the slope through H and -alpha is 2/u + (b - u^2)/2.
    inv_u = [-coefficient / HALFPOINT_POLYNOMIAL[0] for coefficient in HALFPOINT_POLYNOMIAL[1:]]
    polynomial_slope = (EllipticFunction(B, 0, 2), ZERO, EllipticFunction(-1, 0, 2), ZERO)
    slope = [base + 2*value for base, value in zip(polynomial_slope, inv_u)]
    coordinates = (EllipticFunction(A), ONE, ZERO, ZERO)
    shifted_x = [value - term for value, term in zip(halfpoint_product(slope, slope), coordinates)]
    inverse_shifted_x = halfpoint_inverse(shifted_x)
    scale = x3 / (x3 - x5)
    inverse_q = [scale*(basis_term - x5*value) for basis_term, value in zip(BASIS[0], inverse_shifted_x)]
    weighted_inverse_q = halfpoint_product(weight, inverse_q)

    def raw(point):
        first, second, third, fourth = (
            line(point, center) for center in (alpha, alpha2, alpha3, alpha4)
        )
        shifted = add(point, alpha)
        translated_sum = weighted_lines(shifted, weight) + halfpoint_trace(weight)*line(point, negate(alpha))
        u = amplitude*((ONE - q3)*second + third) + translated_sum
        v = -first + amplitude*((ONE - q3)*second - fourth) - weighted_lines(point, weighted_inverse_q)
        return u, v

    constant_u, constant_v = raw(negate(alpha4))

    def functions(point):
        u, v = raw(point)
        return u - constant_u, v - constant_v

    point = EllipticFunction(X), EllipticFunction(0, 1)
    doubled_x = add(point, point)[0]
    q = (doubled_x - x5)*point[0] / (doubled_x*(point[0] - x5))
    u, v = functions(point)
    before_u, before_v = functions(add(point, negate(alpha)))
    after_u, after_v = functions(add(point, alpha))
    assert not (u - before_v + q*(after_v - after_u))
    assert not (v + before_u - before_v - q*after_u)
    assert amplitude*(2*ONE - q3) + halfpoint_trace(weight) == EllipticFunction(-1)
    assert amplitude*q3 + halfpoint_trace(weighted_inverse_q) == EllipticFunction(-1)
    wronskian = (u - v)*after_u + v*after_v
    determinant_degree = wronskian.denominator.degrees()[2]
    assert wronskian.even.degrees()[2] == determinant_degree
    assert 2*wronskian.odd.degrees()[2] + 3 < 2*determinant_degree
    numerator = leading_coefficient_in_x(wronskian.even)
    denominator = leading_coefficient_in_x(wronskian.denominator)
    d = 4*A - B**2
    h = B*d - 8
    p2 = d**3 - 32*h
    assert denominator == -1024*d**4*h**4*p2**6
    x2, y2 = alpha2
    x3, y3 = alpha3
    x2_squared = x2*x2
    x2_fourth = x2_squared*x2_squared
    separation_squared = (x3 - x2)*(x3 - x2)
    assert EllipticFunction(numerator, 0, denominator) == (
        x2_fourth*x2_fourth*y3*y3*y3*alpha6[1]
        / (4*y2*y2*y2*separation_squared*separation_squared)
    )
    print("Verified residue-two recurrence, nonzero residue and determinant at the origin")


if __name__ == "__main__":
    verify()
