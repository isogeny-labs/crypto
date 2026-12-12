"""Specialize the conductor transport on the order-six F7 fixture."""

from collections import Counter
from functools import cache
from itertools import product

from sympy import Poly, symbols

P = 7


class F:
    """F7[i] with i^4 + i + 1 = 0, in increasing coefficient order."""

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
            result[i - 4] -= result[i]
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


def add(left, right):
    if left is O:
        return right
    if right is O:
        return left
    x, y = left
    u, v = right
    if x == u and y == -v:
        return O
    slope = (3 * x * x + 3) / (2 * y) if x == u else (v - y) / (u - x)
    out_x = slope * slope - x - u
    return out_x, slope * (x - out_x) - y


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
    slope = (3 * x * x + 3) / (2 * y) if x == u else (v - y) / (u - x)
    value = ty - y - slope * (tx - x)
    order = 0
    if value == 0:
        # Expand y at the evaluation point using x-tx as a local parameter.
        first = (3 * tx * tx + 3) / (2 * ty)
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
    return ((end[1] * m0 / R[1], m1), (m0, F(0)))


def compose(left, right):
    return tuple(tuple(sum(left[i][r] * right[r][j] for r in range(2)) for j in range(2)) for i in range(2))


def square_rank_two_fibers(identity, alpha):
    field = [F(*coefficients) for coefficients in product(range(P), repeat=4)]
    roots = {}
    for y in field:
        roots.setdefault(y * y, []).append(y)
    points = [O] + [(x, y) for x in field for y in roots.get(x*x*x + 3*x + 1, ())]
    halves = {}
    for point in points:
        halves.setdefault(add(point, point), []).append(point)
    classes = []
    seen = set()
    for difference in points:
        if difference in seen:
            continue
        orbit = [add(difference, multiple(-k, alpha)) for k in range(6)]
        seen.update(orbit)
        seen.update(map(negate, orbit))
        if any(point is O or point[1] == 0 for point in orbit) or len({point[0] for point in orbit}) != 6:
            continue
        ends = [add(R, negate(point)) for point in orbit]
        if any(end is O or end[1] == 0 or len(halves.get(end, ())) != 4 for end in ends):
            continue
        classes.append((orbit, ends))
    for j in (0, 2, 3, 5):
        checked = 0
        for orbit, ends in classes:
            valid = True
            for difference, end in zip(orbit, ends):
                zeros = [add(multiple(-4*j-1, R), multiple(n, difference)) for n in (-2, 1)]
                support = {O, negate(R), negate(difference), negate(add(R, difference)), *halves[end]}
                valid &= not ({R, end} & (support | set(zeros)))
            if not valid:
                continue
            matrix = identity
            for difference, end in zip(orbit, ends):
                matrix = compose(transport(j, difference, halves[end]), matrix)
            assert matrix == identity
            checked += 1
            if checked == 23:
                break
        assert checked == 23
        print(f"residue {j}: identity transport on {checked} distinct fibers")


def main():
    i = symbols("i")
    assert Poly(i**4 + i + 1, i, modulus=P).is_irreducible
    a = F(0, 0, 0, 1), F(3, 2, 5, 1)
    halves = (
        (F(3, 1, 3, 3), F(3, 1, 1, 5)),
        (F(4, 5, 4, 1), F(4, 2, 2, 6)),
        (F(4, 6, 0, 1), F(5, 0, 2, 0)),
        (F(6, 2, 2, 6), F(4, 4, 4, 6)),
    )
    assert all(y * y == x * x * x + 3 * x + 1 for x, y in (R, a, *halves))
    alpha = add(R, R)
    orbit = [add(a, multiple(-k, alpha)) for k in range(6)]
    assert multiple(6, alpha) is O
    assert all(point is not O and point[1] != 0 for point in orbit)
    assert len({point[0] for point in orbit}) == 6
    identity = ((F(1), F(0)), (F(0), F(1)))
    for j in (1, 4):
        product = identity
        for k, difference in enumerate(orbit):
            product = compose(transport(j, difference, [add(half, multiple(k, R)) for half in halves]), product)
        (a00, a01), (a10, a11) = product
        assert product != identity and (a00 - 1) * (a11 - 1) - a01 * a10 == 0
        print(f"residue {j}: fixed dimension 1, transport {product}")
    square_rank_two_fibers(identity, alpha)


if __name__ == "__main__":
    main()
