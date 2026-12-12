"""Verify normalized conductor trace identities on low-order Tate families."""

from functools import reduce
from sys import argv

from sympy.polys.domains import ZZ
from sympy.polys.rings import ring

POLYNOMIALS, v, u = ring("v,u", ZZ)
ZERO, ONE = POLYNOMIALS.zero, POLYNOMIALS.one


def family(order):
    """Return scaled Weierstrass invariants, indexed points and residue centers."""
    if order == 7:
        c, scale = v*(v-1), ONE
        b = v*c
        points = [(ZERO, ZERO), (ZERO, -b), (b, b*c), (c, b-c-c*c)]
        return (1-c)**2-4*b, -(1-c)*b, b*b, -b**3, points, (c, b, None), 1
    if order == 8:
        b, scale = (2*v-1)*(v-1), v
        points = [(ZERO, ZERO), (ZERO, -v**3*b), (v*v*b, v*v*b*b),
                  (v*b, v**3*b-v*v*b-v*b*b), (v**3*(v-1), ZERO)]
        return (v-b)**2-4*b*v*v, -b*(v-b)*v**3, b*b*v**6, -b**3*v**8, points, (v*b,), 1
    if order == 9:
        c, scale = v*v*(v-1), ONE
        b = c*(v*v-v+1)
        x4 = v*(v-1)*(v*v-v+1)
        points = [(ZERO, ZERO), (ZERO, -b), (b, b*c), (c, b-c-c*c), (x4, x4*(v-1)**3)]
        return (1-c)**2-4*b, -(1-c)*b, b*b, -b**3, points, (c, x4, b, None), 4
    if order == 10:
        scale = v*v-3*v+1
        b = v**3*(v-1)*(2*v-1)
        c = -v*(v-1)*(2*v-1)
        x4 = v*v*(v-1)*(2*v-1)
        x5 = -v**3*(v-1)*scale
        points = [(ZERO, ZERO), (ZERO, -b*scale), (b, b*c),
                  (c*scale, b*scale-c*scale**2-c*c*scale), (x4, -x4*(v-1)**3), (x5, ZERO)]
        return (scale-c)**2-4*b, -(scale-c)*b*scale, b*b*scale**2, -b**3*scale**2, points, (c*scale, x5), 1
    if order == 12:
        scale = 8*v
        ab = (v-4)*(v-2)
        smaller = v*v-6*v+12
        larger = v*v-4*v+8
        bnum, cnum = ab*smaller*larger, ab*smaller
        b = 4*bnum
        points = [
            (ZERO, ZERO), (ZERO, -32*v*bnum), (b, 4*bnum*cnum),
            (8*v*cnum, 32*v*bnum-64*v*v*cnum-8*v*cnum*cnum),
            (16*ab*larger, 16*(v-4)**2*(v-2)**4*larger),
            (2*v*bnum, -2*v*(v-4)*(v-2)**5*smaller*larger),
            (-32*(v-2)*smaller, ZERO),
        ]
        return (scale-cnum)**2-4*b, -(scale-cnum)*b*scale, b*b*scale**2, -b**3*scale**2, points, (8*v*cnum, 2*v*bnum), 4
    raise ValueError(f"unsupported order {order}")


def verify(order):
    b2, b4, b6, b8, points, centers, trace_ratio = family(order)
    g = 4*u**3 + b2*u*u + 2*b4*u + b6
    assert all(g.compose(u, x) == y*y for x, y in points[1:])

    # A pair a + bY is reduced using Y² = g(u).
    def add(left, right):
        return left[0]+right[0], left[1]+right[1]

    def scale(pair, coefficient):
        return pair[0]*coefficient, pair[1]*coefficient

    def sub(left, right):
        return add(left, scale(right, -1))

    def mul(left, right):
        a, b = left
        c, d = right
        return a*c+b*d*g, a*d+b*c

    def sq(pair):
        return mul(pair, pair)

    def cancel(pairs):
        common = reduce(lambda a, b: a.gcd(b), (p for pair in pairs for p in pair if p))
        return [tuple(p.exquo(common) for p in pair) for pair in pairs]

    def translated_abscissa(i):
        if i == 0:
            return (u, ZERO), (ONE, ZERO)
        x, y = points[abs(i)]
        y = y if i > 0 else -y
        dx = u-x
        return (g+y*y-(b2+4*u+4*x)*dx*dx, -2*y), (4*dx*dx, ZERO)

    def recurrence_entry(numerator, denominator, center):
        n2, d2 = sq(numerator), sq(denominator)
        nd = mul(numerator, denominator)
        phi = sub(sub(sub(sq(n2), scale(mul(n2, d2), b4)), scale(mul(nd, d2), 2*b6)), scale(sq(d2), b8))
        g_homogeneous = add(add(scale(mul(n2, nd), 4), scale(mul(n2, d2), b2)),
                            add(scale(mul(nd, d2), 2*b4), scale(sq(d2), b6)))
        if center is None:
            return mul(numerator, g_homogeneous), mul(denominator, phi)
        return (mul(sub(phi, scale(g_homogeneous, center)), numerator),
                mul(phi, sub(numerator, scale(denominator, center))))

    def compose(left, right):
        entries = [add(mul(left[i][0], right[0][j]), mul(left[i][1], right[1][j])) for i in range(2) for j in range(2)]
        a, b, c, d = cancel(entries)
        return ((a, b), (c, d))

    orbit = [i if 2*i >= -order else i+order for i in range(0, -order, -1)]
    for residue, center in enumerate(centers, 1):
        matrix = (((ONE, ZERO), (ZERO, ZERO)), ((ZERO, ZERO), (ONE, ZERO)))
        for i in orbit:
            numerator, denominator = cancel(recurrence_entry(*translated_abscissa(i), center))
            step = ((scale(denominator, -1), scale(numerator, -1)), (denominator, (ZERO, ZERO)))
            matrix = compose(step, matrix)
        (a, b), (c, d) = matrix
        trace, determinant = add(a, d), sub(mul(a, d), mul(b, c))
        assert not any(sub(sq(trace), scale(determinant, trace_ratio)))
        print(f"order {order}, residue {residue}: squared trace = {trace_ratio} * determinant", flush=True)
        if order == 12 and residue == 1:
            assert not any(b) and not any(c) and not any(sub(a, d))
            print("order 12, residue 1: scalar matrix product", flush=True)


if __name__ == "__main__":
    for order in (map(int, argv[1:]) if len(argv) > 1 else (7, 8, 9, 10)):
        verify(order)
