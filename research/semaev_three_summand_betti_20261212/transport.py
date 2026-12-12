"""Certify generic conductor transport ranks on synthetic prime-field fixtures."""

from collections import Counter
from functools import cache
from itertools import product

from sympy import Poly, symbols

P = 7
MODULUS_CONSTANT = 1
CURVE_A = 3
CURVE_B = 1


class F:
    """The configured quartic field, in increasing coefficient order."""

    def __init__(self, *coefficients):
        self.coefficients = tuple(x % P for x in (coefficients + (0,) * 4)[:4])

    def __add__(self, other):
        if isinstance(other, int):
            other = F(other)
        return F(*(x + y for x, y in zip(self.coefficients, other.coefficients)))

    __radd__ = __add__

    def __neg__(self):
        return F(*(-x for x in self.coefficients))

    def __sub__(self, other):
        return self + -other

    def __rsub__(self, other):
        return other + -self

    def __mul__(self, other):
        if isinstance(other, int):
            return F(*(x * other for x in self.coefficients))
        result = [0] * 7
        for i, x in enumerate(self.coefficients):
            for j, y in enumerate(other.coefficients):
                result[i + j] += x * y
        for i in range(6, 3, -1):
            result[i - 4] -= MODULUS_CONSTANT * result[i]
            result[i - 3] -= result[i]
        return F(*result[:4])

    __rmul__ = __mul__

    def __eq__(self, other):
        if isinstance(other, int):
            other = F(other)
        return isinstance(other, F) and self.coefficients == other.coefficients

    def __hash__(self):
        return hash(self.coefficients)

    def __repr__(self):
        return str(self.coefficients)

    @cache
    def inverse(self):
        assert self != 0
        power = P**4 - 2
        result = F(1)
        base = self
        while power:
            if power % 2:
                result *= base
            base *= base
            power //= 2
        return result

    def __truediv__(self, other):
        if isinstance(other, int):
            other = F(other)
        return self * other.inverse()


O = None
R = (F(2), F(1))


def negate(point):
    return O if point is O else (point[0], -point[1])


def curve_add(left, right, curve_a):
    if left is O:
        return right
    if right is O:
        return left
    x, y = left
    u, v = right
    if x == u and y == -v:
        return O
    slope = (3 * x * x + curve_a) / (2 * y) if x == u else (v - y) / (u - x)
    out_x = slope * slope - x - u
    return out_x, slope * (x - out_x) - y


def add(left, right):
    return curve_add(left, right, CURVE_A)


def multiple(n, point):
    result = O
    for _ in range(abs(n)):
        result = add(result, point)
    return negate(result) if n < 0 else result


def line_value(left, right, point):
    """Order and leading value of the addition line divided by its vertical line."""
    if left is O or right is O:
        return 0, F(1)
    tx, ty = point
    assert ty != 0
    x, y = left
    u, v = right
    if x == u and y == -v:
        return (1, F(1)) if tx == x else (0, tx - x)
    slope = (3 * x * x + CURVE_A) / (2 * y) if x == u else (v - y) / (u - x)
    value = ty - y - slope * (tx - x)
    order = 0
    if value == 0:
        # Expand y at the evaluation point using x-tx as a local parameter.
        first = (3 * tx * tx + CURVE_A) / (2 * ty)
        second = (3 * tx - first * first) / (2 * ty)
        third = (1 - 2 * first * second) / (2 * ty)
        order, value = next((k, term) for k, term in enumerate((first - slope, second, third), 1) if term != 0)
    out_x = add(left, right)[0]
    return (order - 1, value) if tx == out_x else (order, value / (tx - out_x))


def reduce_positive_divisor(points, at):
    total = O
    order = 0
    value = F(1)
    for point, count in points:
        for _ in range(count):
            increment, leading = line_value(total, point, at)
            order += increment
            value *= leading
            total = add(total, point)
    return total, order, value


def principal_value(divisor, zero, at):
    difference = divisor.copy()
    difference[zero] -= 1
    zeros = [(point, -n) for point, n in difference.items() if n < 0]
    poles = [(point, n) for point, n in difference.items() if n > 0]
    assert sum(n for _, n in zeros) == sum(n for _, n in poles)
    zero_sum, zero_order, a = reduce_positive_divisor(zeros, at)
    pole_sum, pole_order, b = reduce_positive_divisor(poles, at)
    assert zero_sum == pole_sum and zero_order == pole_order
    return a / b


def transport(j, difference, halves):
    end = add(R, negate(difference))
    assert end is not O and end[1] != 0
    assert len(set(halves)) == 4 and all(add(half, half) == end for half in halves)
    ratios = []
    for i in (0, 1):
        divisor = Counter()
        divisor[O] += 4 * (4 * j + 1 + i)
        divisor[negate(R)] -= 4 * j + 1 + i
        divisor[negate(difference)] += 4 * (4 * j + 2 - i)
        divisor[negate(add(R, difference))] -= 4 * j + 2 - i
        for half in halves:
            divisor[half] -= 6 * j + 2
        zero = add(multiple(-4 * j - 1, R), multiple(1 if i else -2, difference))
        assert all(divisor[point] == 0 and zero != point for point in (R, end))
        ratios.append(principal_value(divisor, zero, end) / principal_value(divisor, zero, R))
    m0, m1 = ratios
    alpha = add(R, R)
    center = multiple(2 * j + 1, alpha)
    doubled = add(difference, difference)
    if doubled is O:
        expected = F(0) if center is O else (difference[0] - alpha[0]) / (difference[0] - center[0])
    elif center is O:
        expected = (difference[0] - alpha[0]) / (doubled[0] - alpha[0])
    else:
        expected = ((doubled[0] - center[0]) * (difference[0] - alpha[0])) / ((doubled[0] - alpha[0]) * (difference[0] - center[0]))
    start_ordinate = add(difference, R)[1]
    end_ordinate = -end[1]
    observed = -(R[1] * R[1] * m1) / (m0 * start_ordinate * end_ordinate)
    assert observed == expected
    return ((end[1] * m0 / R[1], m1), (m0, F(0)))


def compose(left, right):
    return tuple(tuple(sum(left[i][r] * right[r][j] for r in range(2)) for j in range(2)) for i in range(2))


def regular_scalar_derivative(field, curve, target, point, order, residue):
    """Verify regular identity transport and return its invariant derivative."""
    a, b = curve
    zero, one = field(0), field(1)
    x, y = point
    assert y*y == x*x*x+a*x+b
    alpha = curve_add(target, target, a)
    subgroup = [O]
    for _ in range(order):
        subgroup.append(curve_add(subgroup[-1], alpha, a))
    assert subgroup[-1] is O and all(value is not O for value in subgroup[1:-1])
    assert curve_add(point, point, a) not in subgroup
    x_alpha, x_center = alpha[0], subgroup[(2*residue+1) % order][0]
    inverse_alpha = negate(alpha)
    row0, row1 = [one, zero], [zero, one]
    derivative0, derivative1 = [zero, zero], [zero, zero]
    for _ in range(order):
        x, y = point
        u, v = curve_add(point, point, a)
        factors = u-x_center, x-x_alpha, u-x_alpha, x-x_center
        assert all(value != zero for value in factors)
        q = factors[0]*factors[1]/(factors[2]*factors[3])
        # dx/dt = 2y, and doubling multiplies the invariant differential by two.
        dq = q*(4*v/factors[0]+2*y/factors[1]-4*v/factors[2]-2*y/factors[3])
        derivative0, derivative1 = (
            [-c-q*s-dq*r for c, s, r in zip(derivative0, derivative1, row1)], derivative0
        )
        row0, row1 = [-c-q*s for c, s in zip(row0, row1)], row0
        point = curve_add(point, inverse_alpha, a)
    assert row0 == [one, zero] and row1 == [zero, one]
    return derivative0, derivative1


def regular_cycles(alpha, order):
    field = [F(*coefficients) for coefficients in product(range(P), repeat=4)]
    roots = {}
    for y in field:
        roots.setdefault(y * y, []).append(y)
    points = [O] + [(x, y) for x in field for y in roots.get(x*x*x + CURVE_A*x + CURVE_B, ())]
    halves = {}
    for point in points:
        halves.setdefault(add(point, point), []).append(point)
    classes = []
    seen = set()
    offsets = [multiple(-k, alpha) for k in range(order)]
    for difference in points:
        if difference in seen:
            continue
        orbit = [add(difference, offset) for offset in offsets]
        seen.update(orbit)
        seen.update(map(negate, orbit))
        if any(point is O or point[1] == 0 for point in orbit) or len({point[0] for point in orbit}) != order:
            continue
        ends = [add(R, negate(point)) for point in orbit]
        if any(end is O or end[1] == 0 or len(halves.get(end, ())) != 4 for end in ends):
            continue
        classes.append([(difference, end, halves[end]) for difference, end in zip(orbit, ends)])
    return classes


def valid_frames(j, cycle):
    for difference, end, halves in cycle:
        zeros = {add(multiple(-4 * j - 1, R), multiple(n, difference)) for n in (-2, 1)}
        support = {O, negate(R), negate(difference), negate(add(R, difference)), *halves}
        if {R, end} & (support | zeros):
            return False
    return True


def check_case(prime, curve_a, curve_b, x, y, modulus_constant, ranks):
    global P, CURVE_A, CURVE_B, MODULUS_CONSTANT, R
    P, CURVE_A, CURVE_B, MODULUS_CONSTANT = prime, curve_a, curve_b, modulus_constant
    F.inverse.cache_clear()
    R = F(x), F(y)
    i = symbols("i")
    assert Poly(i**4 + i + MODULUS_CONSTANT, i, modulus=P).is_irreducible
    assert (y * y - x * x * x - CURVE_A * x - CURVE_B) % P == 0
    alpha = add(R, R)
    order = 2 * len(ranks)
    assert multiple(order, alpha) is O and all(multiple(k, alpha) is not O for k in range(1, order))
    identity = ((F(1), F(0)), (F(0), F(1)))
    cycles = regular_cycles(alpha, order)
    for j, rank in enumerate(ranks):
        limit = 1 if rank == 1 else 4 * order - 1
        checked = 0
        for cycle in cycles:
            if not valid_frames(j, cycle):
                continue
            matrix = identity
            for difference, _, halves in cycle:
                matrix = compose(transport(j, difference, halves), matrix)
            if rank == 1:
                (a, b), (c, d) = matrix
                assert a * d - b * c == 1
                assert matrix != identity and (a - 1) * (d - 1) - b * c == 0
            else:
                assert matrix == identity
            checked += 1
            if checked == limit:
                break
        assert checked == limit
        print(f"p={P}, residue {j}: fixed dimension {rank} on {checked} distinct fibers", flush=True)


def check_zero_center():
    global P, CURVE_A, CURVE_B, MODULUS_CONSTANT, R
    P, CURVE_A, CURVE_B, MODULUS_CONSTANT = 5, 3, 0, 4
    F.inverse.cache_clear()
    R = F(1), F(2)
    alpha = add(R, R)
    assert alpha is not O and multiple(5, alpha) is O
    cycles = [cycle for cycle in regular_cycles(alpha, 5) if valid_frames(2, cycle)]
    assert cycles
    for cycle in cycles:
        for difference, _, halves in cycle:
            transport(2, difference, halves)
    print(f"p=5, residue 2: zero-center recurrence on {len(cycles)} distinct fibers", flush=True)


def check_half_period_branch():
    global P, CURVE_A, CURVE_B, MODULUS_CONSTANT, R
    P, CURVE_A, CURVE_B, MODULUS_CONSTANT = 7, 3, 1, 1
    F.inverse.cache_clear()
    R = F(2), F(1)
    alpha = add(R, R)
    subgroup = {multiple(i, alpha) for i in range(6)}
    field = [F(*coefficients) for coefficients in product(range(P), repeat=4)]
    roots = {}
    for y in field:
        roots.setdefault(y*y, []).append(y)
    halves = {}
    for x in field:
        for y in roots.get(x*x*x + CURVE_A*x + CURVE_B, ()):
            halves.setdefault(add((x, y), (x, y)), []).append((x, y))
    for x in field:
        point = x, F(0)
        if x*x*x + CURVE_A*x + CURVE_B != 0 or point in subgroup:
            continue
        orbit = [add(point, multiple(-i, alpha)) for i in range(6)]
        ends = [add(R, negate(difference)) for difference in orbit]
        if all(len(halves.get(end, ())) == 4 for end in ends):
            break
    else:
        raise AssertionError("no split evaluations on the selected branch")
    identity = ((F(1), F(0)), (F(0), F(1)))
    for j in (0, 2, 3, 5):
        product_at_branch = identity
        transfers = [transport(j, difference, halves[end]) for difference, end in zip(orbit, ends)]
        for matrix in transfers:
            product_at_branch = compose(matrix, product_at_branch)
        assert product_at_branch == identity
        m0, m1 = transfers[0][1][0], transfers[0][0][1]
        assert m0 * m1 == 1
        print(f"p=7, residue {j}: identity transport and antidiagonal branch action")


def check_order_nine_sign():
    global P, CURVE_A, CURVE_B, MODULUS_CONSTANT, R
    P, CURVE_A, CURVE_B, MODULUS_CONSTANT = 11, 1, 3, 2
    F.inverse.cache_clear()
    R = F(4), F(4)
    alpha = add(R, R)
    assert multiple(9, alpha) is O and multiple(3, alpha) is not O
    identity = ((F(1), F(0)), (F(0), F(1)))
    cycles = regular_cycles(alpha, 9)
    for residue in (1, 2, 3, 4):
        cycle = next(cycle for cycle in cycles if valid_frames(residue, cycle))
        matrix = identity
        for difference, _, halves in cycle:
            matrix = compose(transport(residue, difference, halves), matrix)
        (a, b), (c, d) = matrix
        assert a*d - b*c == 1 and a+d == -2
        print(f"p=11, order 9 residue {residue}: transport trace -2")


def check_normalized_case(prime, curve_a, curve_b, x, y, modulus, ranks, witnesses):
    global P, CURVE_A, CURVE_B, MODULUS_CONSTANT
    P, CURVE_A, CURVE_B, MODULUS_CONSTANT = prime, curve_a, curve_b, modulus
    F.inverse.cache_clear()
    i = symbols("i")
    assert Poly(i**4 + i + MODULUS_CONSTANT, i, modulus=P).is_irreducible
    assert (y*y - x*x*x - CURVE_A*x - CURVE_B) % P == 0
    assert (4*CURVE_A**3 + 27*CURVE_B**2) % P != 0
    alpha = multiple(2, (F(x), F(y)))
    order = 2 * len(ranks)
    assert multiple(order, alpha) is O
    assert all(multiple(k, alpha) is not O for k in range(1, order))
    offsets = [multiple(-k, alpha) for k in range(order)]
    abscissa = alpha[0]
    centers = [multiple(2 * j + 1, alpha)[0] for j in range(order // 2)]
    # Eleven disjoint translation orbits give more than 10 * order zeros.
    # Each entry of the normalized product has poles bounded by the sum
    # of the step pole divisors, each of degree at most 2 + 4 * 2.
    seen = set()
    zero, one = F(0), F(1)
    for witness_index, (x_coefficients, y_coefficients) in enumerate(witnesses):
        x, y = F(*x_coefficients), F(*y_coefficients)
        assert y*y == x*x*x + CURVE_A*x + CURVE_B
        orbit = [add((x, y), offset) for offset in offsets]
        assert O not in orbit and len(set(orbit)) == order and seen.isdisjoint(orbit)
        seen.update(orbit)
        doubled = [multiple(2, point) for point in orbit]
        assert O not in doubled
        for center, rank in zip(centers, ranks):
            if rank == 1 and witness_index != 0:
                continue
            assert all(point[0] not in (abscissa, center) for point in orbit + doubled)
            matrix = ((one, zero), (zero, one))
            for (t, _), (u, _) in zip(orbit, doubled):
                q = (u - center) * (t - abscissa) / ((u - abscissa) * (t - center))
                matrix = compose(((-one, -q), (one, zero)), matrix)
            (a, b), (c, d) = matrix
            assert (a+d)*(a+d) == 4*(a*d-b*c)
            assert (a == d and b == c == zero) == (rank == 2)
    assert len(seen) > 10 * order
    print(f"p={P}, order {order}: first half-period ranks {ranks}", flush=True)


def check_normalized_fixtures():
    order_eighteen = (
        ((0, 0, 0, 26), (0, 24, 13, 25)),
        ((0, 0, 1, 12), (2, 14, 16, 15)),
        ((0, 0, 1, 17), (2, 1, 5, 28)),
        ((0, 0, 2, 23), (1, 21, 0, 26)),
        ((0, 0, 4, 3), (1, 24, 17, 12)),
        ((0, 0, 5, 5), (0, 27, 9, 23)),
        ((0, 0, 6, 10), (1, 19, 22, 23)),
        ((0, 0, 6, 18), (0, 20, 9, 26)),
        ((0, 0, 7, 3), (1, 21, 23, 12)),
        ((0, 0, 8, 1), (2, 2, 22, 26)),
        ((0, 0, 8, 22), (2, 1, 24, 11)),
    )
    order_twenty_four = (
        ((0, 0, 0, 6), (0, 30, 14, 10)),
        ((0, 0, 0, 25), (1, 3, 7, 29)),
        ((0, 0, 0, 28), (1, 11, 30, 18)),
        ((0, 0, 0, 36), (0, 29, 18, 26)),
        ((0, 0, 1, 7), (0, 26, 10, 18)),
        ((0, 0, 1, 26), (0, 19, 27, 3)),
        ((0, 0, 1, 30), (1, 19, 34, 15)),
        ((0, 0, 2, 10), (1, 36, 30, 18)),
        ((0, 0, 2, 36), (1, 7, 13, 25)),
        ((0, 0, 3, 24), (0, 30, 1, 35)),
        ((0, 0, 4, 9), (1, 22, 27, 27)),
    )
    check_normalized_case(29, 1, 28, 1, 1, 5, (2, 2, 2, 1, 1, 1, 2, 2, 2), order_eighteen)
    ranks = (2, 2, 2, 2, 1, 1, 1, 1, 2, 2, 2, 2)
    check_normalized_case(37, 1, 36, 4, 17, 2, ranks, order_twenty_four)


def main():
    cases = (
        (7, 3, 1, 2, 1, 1, (2, 1, 2)),
        (11, 0, 4, 1, 4, 2, (2, 1, 2)),
        (13, 1, 2, 6, 4, 1, (2, 1, 2)),
        (17, 1, 15, 4, 7, 4, (2, 2, 1, 1, 2, 2)),
    )
    for case in cases:
        check_case(*case)
    check_zero_center()
    check_half_period_branch()
    check_order_nine_sign()
    check_normalized_fixtures()


if __name__ == "__main__":
    main()
