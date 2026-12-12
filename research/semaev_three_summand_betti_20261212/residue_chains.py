"""Construct and verify cubic-multiplier solutions over the generic elliptic function field."""

from sys import argv

from residue_one import A, B, X, EllipticFunction, add, leading_coefficient_in_x, line, negate
from residue_two import BASIS, ONE, ZERO, halfpoint_inverse, halfpoint_product, halfpoint_trace, weighted_lines

CUBIC_POWERS = ((1, 0), (0, 1), (-1, -1))
EMPTY_WEIGHT = (ZERO, ZERO, ZERO, ZERO)


def solve_boundary(rows):
    for column in range(4):
        nonzero_rows = [i for i in range(column, 4) if rows[i][column]]
        if not nonzero_rows:
            raise ValueError("singular four-equation boundary system")
        pivot = min(nonzero_rows, key=lambda i: len(rows[i][column].even) + len(rows[i][column].denominator))
        rows[column], rows[pivot] = rows[pivot], rows[column]
        leading = rows[column][column]
        rows[column] = [entry / leading for entry in rows[column]]
        for i, row in enumerate(rows):
            if i != column and row[column]:
                rows[i] = [entry - row[column]*value for entry, value in zip(row, rows[column])]
    return [row[-1] for row in rows]


def integral_polynomial(value):
    assert not value.odd and value.denominator == 1
    return value.even


def check_residue_three_determinant(multiples, normalization, coefficients, wronskian):
    x2, y2 = multiples[2]
    x3, y3 = multiples[3]
    x4, y4 = multiples[4]
    x6, y6 = multiples[6]
    x9, y9 = add(multiples[6], multiples[3])
    d = 4*A - B**2
    h = B*d - 8
    assert EllipticFunction(h) == 8*y2
    ordinate_three = integral_polynomial(EllipticFunction(-d**3)*y3)
    order_seven = integral_polynomial(EllipticFunction(16*d**2*h**2)*(x4 - x3))
    order_eight = integral_polynomial(EllipticFunction(-64*h**3)*y4)
    order_nine = integral_polynomial(EllipticFunction(-4*d**2*ordinate_three**2)*(x6 - x3))
    order_fifteen = integral_polynomial(
        EllipticFunction(ordinate_three**2*order_nine**2)*(x9 - x6) / (x3 - x2)
    )
    six_ordinate = integral_polynomial(EllipticFunction(8*d**3*ordinate_three**3, 0, h)*y6)
    nine_ordinate = integral_polynomial(EllipticFunction(d**3*order_nine**3, 0, ordinate_three)*y9)

    # Powers of two are units in the admissible characteristics.
    assert not ((2**20*order_seven*order_eight*order_fifteen) % normalization.denominator)
    amplitude_denominator = 2**20*order_eight*order_nine*order_fifteen*order_seven**2
    assert all(not (amplitude_denominator % coefficient.denominator) for coefficient in coefficients)
    degree = wronskian.denominator.degrees()[2]
    assert wronskian.even.degrees()[2] == degree
    assert 2*wronskian.odd.degrees()[2] + 3 < 2*degree
    limit = EllipticFunction(
        leading_coefficient_in_x(wronskian.even), 0, leading_coefficient_in_x(wronskian.denominator)
    )
    assert limit == EllipticFunction(
        -d**4*order_nine*six_ordinate*nine_ordinate,
        0,
        256*h**2*order_seven**4*order_eight**4,
    )


def verify(residue):
    assert residue >= 3
    center_index = 2*residue + 1
    alpha = ZERO, ONE
    multiples = {1: alpha}
    for n in range(2, center_index + 2):
        multiples[n] = add(multiples[n - 1], alpha) if n % 2 else add(multiples[n // 2], multiples[n // 2])
    center_x, center_y = multiples[center_index]

    def weight(x, doubled_x):
        return (doubled_x - center_x)*x / (doubled_x*(x - center_x))

    def q(point):
        return weight(point[0], add(point, point)[0])

    # Strip the cubic powers off the pole residues before propagating them.
    integer_amplitudes = [ZERO] * (center_index + 1)
    integer_amplitudes[center_index - 1] = ONE
    for i in range(center_index - 1, 1, -1):
        integer_amplitudes[i - 1] = -integer_amplitudes[i] - q(multiples[i])*integer_amplitudes[i + 1]
    normalization = -ONE / integer_amplitudes[1]
    integer_amplitudes = [amplitude * normalization for amplitude in integer_amplitudes]

    # Start at a half of -alpha and translate it successively by -alpha.
    halfpoint_x = BASIS[1]
    halfpoint_y = ONE, EllipticFunction(B, 0, 2), ZERO, EllipticFunction(-1, 0, 2)
    curve_translation = EllipticFunction(A), ZERO, ZERO, ZERO
    inverse_weights = {}
    for k in range(1, residue):
        slope = halfpoint_product((halfpoint_y[0] + ONE, *halfpoint_y[1:]), halfpoint_inverse(halfpoint_x))
        translated_x = [
            value - x - coefficient
            for value, x, coefficient in zip(halfpoint_product(slope, slope), halfpoint_x, curve_translation)
        ]
        offset = [x - new_x for x, new_x in zip(halfpoint_x, translated_x)]
        halfpoint_y = [value - y for value, y in zip(halfpoint_product(slope, offset), halfpoint_y)]
        halfpoint_x = translated_x
        doubled_x = multiples[2*k + 1][0]
        factor = doubled_x / (doubled_x - center_x)
        inverse_weights[k] = [
            factor*(unit - center_x*entry) for unit, entry in zip(BASIS[0], halfpoint_inverse(halfpoint_x))
        ]

    halfpoint_amplitudes = [EMPTY_WEIGHT] * (residue + 1)
    halfpoint_amplitudes[residue - 1] = BASIS[0]
    for k in range(residue - 1, 0, -1):
        previous = [-left - right for left, right in zip(halfpoint_amplitudes[k], halfpoint_amplitudes[k + 1])]
        halfpoint_amplitudes[k - 1] = halfpoint_product(previous, inverse_weights[k])
    weighted_basis = [
        [halfpoint_product(vector, amplitude) for amplitude in halfpoint_amplitudes[:residue]] for vector in BASIS
    ]

    def components(point=None):
        # Without an evaluation point, return sums of finite-pole residues.
        u, v = ZERO, ZERO
        for i in range(1, center_index):
            real, cubic = CUBIC_POWERS[i % 3]
            value = integer_amplitudes[i]
            if point is not None:
                value *= line(point, multiples[i])
            u += real*value
            v += cubic*value
        result = [(u, v)]
        if point is not None:
            shifts = [point] + [add(point, multiples[k]) for k in range(1, residue)]
            corrections = [ZERO] + [line(point, negate(multiples[k])) for k in range(1, residue)]
        for weights in weighted_basis:
            u, v = ZERO, ZERO
            for k, weighted_amplitude in enumerate(weights):
                real, cubic = CUBIC_POWERS[(1 - k) % 3]
                value = halfpoint_trace(weighted_amplitude)
                if point is not None:
                    value = weighted_lines(shifts[k], weighted_amplitude) + value*corrections[k]
                u += real*value
                v += cubic*value
            result.append((u, v))
        return result

    constants = components(negate(multiples[center_index - 1]))

    def normalized(point):
        return [(u - first, v - second) for (u, v), (first, second) in zip(components(point), constants)]

    # Impose residue 1 at the origin and cancel both coefficients at the positive center.
    sums = components()
    rows = [
        [value[axis] for value in sums[1:]] + [-sums[0][axis] - EllipticFunction(int(axis == 0))]
        for axis in range(2)
    ]
    doubled_x = add(multiples[center_index], multiples[center_index])[0]
    q_residue = (doubled_x - center_x)*center_x / (doubled_x*2*center_y)
    boundary = normalized(multiples[center_index + 1])
    phase = CUBIC_POWERS[(center_index + 1) % 3]
    for axis in range(2):
        endpoint = phase[axis]*integer_amplitudes[center_index - 1] / q_residue
        rows.append([value[axis] for value in boundary[1:]] + [-boundary[0][axis] - endpoint])
    coefficients = [ONE] + solve_boundary(rows)

    def solution(point):
        return tuple(sum((c*value for c, value in zip(coefficients, axis)), ZERO) for axis in zip(*normalized(point)))

    point = EllipticFunction(X), EllipticFunction(0, 1)
    u, v = solution(point)
    before_u, before_v = solution(add(point, negate(alpha)))
    after_u, after_v = solution(add(point, alpha))
    recurrence_weight = q(point)
    assert not (u - before_v + recurrence_weight*(after_v - after_u))
    assert not (v + before_u - before_v - recurrence_weight*after_u)
    print(f"Verified generic cubic-multiplier recurrence in residue {residue}", flush=True)
    if residue == 3:
        wronskian = (u - v)*after_u + v*after_v
        check_residue_three_determinant(multiples, normalization, coefficients, wronskian)
        print("Verified residue-three determinant limit and amplitude denominators", flush=True)


if __name__ == "__main__":
    for residue in (map(int, argv[1:]) if len(argv) > 1 else (3,)):
        verify(residue)
