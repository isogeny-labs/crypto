"""Verify the normalized trace limits on the order-eleven and order-thirteen Tate families."""

from sys import argv

from sympy.polys.domains import QQ
from sympy.polys.fields import field

F, t = field("t", QQ)
A = t**3 - 3*t*t + 4*t
A3 = t**4 - 5*t**3 + 9*t*t - 4*t + 2
B3 = t**3 - 6*t*t + 3*t - 1
C3 = t**3

class Quadratic:
    """The quadratic Tate parameter field, with v² = A*v - t."""
    __slots__ = ('a', 'b')

    def __init__(self, a=0, b=0):
        self.a = F(a)
        self.b = F(b)

    @classmethod
    def cast(cls, x):
        return x if isinstance(x, Quadratic) else Quadratic(x)

    def __add__(a, b):
        b = Quadratic.cast(b)
        return Quadratic(a.a + b.a, a.b + b.b)
    __radd__ = __add__

    def __neg__(a):
        return Quadratic(-a.a, -a.b)

    def __sub__(a, b):
        return a + -Quadratic.cast(b)

    def __rsub__(a, b):
        return Quadratic.cast(b) + -a

    def __mul__(a, b):
        b = Quadratic.cast(b)
        s = a.b * b.b
        return Quadratic(a.a * b.a - t * s, a.a * b.b + a.b * b.a + A * s)
    __rmul__ = __mul__

    def inv(a):
        norm = a.a * a.a + A * a.a * a.b + t * a.b * a.b
        return Quadratic((a.a + A * a.b) / norm, -a.b / norm)

    def __truediv__(a, b):
        return a * Quadratic.cast(b).inv()

    def __rtruediv__(a, b):
        return Quadratic.cast(b) * a.inv()

    def __pow__(a, n):
        if n < 0:
            return a.inv() ** (-n)
        v = Quadratic(1)
        while n:
            if n % 2:
                v = v * a
            a = a * a
            n //= 2
        return v

    def __eq__(a, b):
        b = Quadratic.cast(b)
        return a.a == b.a and a.b == b.b

    def __bool__(self):
        return bool(self.a) or bool(self.b)

    def __repr__(self):
        return f'{self.a} + {self.b}*v'


class Cubic:
    __slots__ = ('v',)

    def __init__(self, a=0, b=0, c=0):
        self.v = (F(a), F(b), F(c))

    @classmethod
    def cast(cls, x):
        return x if isinstance(x, Cubic) else Cubic(x)

    def __add__(a, b):
        b = Cubic.cast(b)
        return Cubic(*(x + y for x, y in zip(a.v, b.v)))
    __radd__ = __add__

    def __neg__(a):
        return Cubic(*(-x for x in a.v))

    def __sub__(a, b):
        return a + -Cubic.cast(b)

    def __rsub__(a, b):
        return Cubic.cast(b) + -a

    def __mul__(a, b):
        b = Cubic.cast(b)
        z = [F.zero] * 5
        for i, x in enumerate(a.v):
            for j, y in enumerate(b.v):
                z[i + j] += x * y
        for i in (4, 3):
            z[i - 3] += C3 * z[i]
            z[i - 2] += B3 * z[i]
            z[i - 1] += A3 * z[i]
        return Cubic(*z[:3])
    __rmul__ = __mul__

    def inv(a):
        x, y, z = [(a * Cubic(*basis)).v for basis in [(1, 0, 0), (0, 1, 0), (0, 0, 1)]]
        d0 = y[1] * z[2] - y[2] * z[1]
        d1 = z[1] * x[2] - z[2] * x[1]
        d2 = x[1] * y[2] - x[2] * y[1]
        det = x[0] * d0 + y[0] * d1 + z[0] * d2
        return Cubic(d0 / det, d1 / det, d2 / det)

    def __truediv__(a, b):
        return a * Cubic.cast(b).inv()

    def __rtruediv__(a, b):
        return Cubic.cast(b) * a.inv()

    def __pow__(a, n):
        if n < 0:
            return a.inv() ** (-n)
        v = Cubic(1)
        while n:
            if n % 2:
                v = v * a
            a = a * a
            n //= 2
        return v

    def __eq__(a, b):
        return a.v == Cubic.cast(b).v

    def __bool__(self):
        return any(self.v)

    def __repr__(self):
        return str(self.v)

def S(a):
    return [K.cast(a)] + [Z] * (CAP - 1)

def add(a, b):
    return [x + y for x, y in zip(a, b)]

def sc(k, a):
    return [k * x for x in a]

def sub(a, b):
    return add(a, sc(-1, b))

def sh(a, k):
    return ([Z] * k + a)[:CAP] if k >= 0 else a[-k:] + [Z] * -k

def mul(a, b):
    out = [Z] * CAP
    for i, x in enumerate(a):
        if not x:
            continue
        for j, y in enumerate(b[:CAP - i]):
            if y:
                out[i + j] = out[i + j] + x * y
    return out

def sq(a):
    return mul(a, a)

def div(a, b):
    inv = b[0].inv()
    out = []
    for j in range(CAP):
        out.append((a[j] - sum((b[i + 1] * out[j - i - 1] for i in range(j)), Z)) * inv)
    return out

def order(a):
    return next((i for i, x in enumerate(a) if x), CAP)

def verify(N):
    global CAP, K, Z, I
    K = Quadratic if N == 11 else Cubic
    v = K(0, 1)
    c = (v-1)*t
    b = v*c
    b2 = (1-c)**2-4*b
    b4 = -(1-c)*b
    b6 = b*b
    b8 = -b**3
    points = [
        None,
        (K(0), -b),
        (b, b*c),
        (c, b-c-c*c),
        (b*(b-c)/c**2, -b*(2*b*b-b*c*c-3*b*c+c*c)/c**3),
        (-b*c*(b-c*c-c)/(b-c)**2, -b*(b**3-3*b*b*c*c-2*b*b*c+b*c**4+3*b*c**3+b*c*c+c**5)/(b-c)**3),
    ]
    if N == 13:
        x6 = (b-c)*(b*b-b*c-c**3)/(b-c-c*c)**2
        y6 = -(b-c-c*c) - (12*c*c+2*b2*c+2*b4)*(x6-c)/(2*(b-c-c*c))
        points.append((x6, y6))
    for x, y in points[1:]:
        assert y*y == 4*x**3+b2*x*x+2*b4*x+b6
    CAP = 13
    Z, I = K(0), K(1)
    # Write x(B)=H/z² and Y(B)=-2H/z³ in the formal parameter z.
    def h_equation(h):
        hsq = sq(h)
        return add(sub(mul(h, hsq), hsq), add(sh(sc(b2 / 4, hsq), 2), add(sh(sc(b4 / 2, h), 4), sh(S(b6 / 4), 6))))
    h = S(1)
    for n in range(2, CAP, 2):
        h[n] = -h_equation(h)[n]
    h2 = div(add(sub(sub(sq(sq(h)), sh(sc(b4, sq(h)), 4)), sh(sc(2 * b6, h), 6)), sh(S(-b8), 8)), add(add(sc(4, mul(h, sq(h))), sh(sc(b2, sq(h)), 2)), add(sh(sc(2 * b4, h), 4), sh(S(b6), 6))))
    k = sc(-2, h)
    k2 = add(sc(2, h), div(mul(add(add(sc(12, sq(h)), sh(sc(2 * b2, h), 2)), sh(S(2 * b4), 4)), sub(h2, h)), sc(4, h)))

    def scaled_x(i, H, K_):
        """Return z² times the abscissa after addition by [i]alpha."""
        if i % N == 0:
            return H
        i = (i + N//2) % N - N//2
        x, y = points[abs(i)]
        y = y if i > 0 else -y
        den = sc(4, sq(sub(H, sh(S(x), 2))))
        return sub(sub(div(sq(sub(K_, sh(S(y), 3))), den), H), sh(S(b2 / 4 + x), 2))

    def mm(M, N):
        return tuple((tuple((add(mul(M[i][0], N[0][j]), mul(M[i][1], N[1][j])) for j in range(2))) for i in range(2)))
    xx = [scaled_x(-i, h, k) for i in range(N)]
    yy = [scaled_x(-2 * i, h2, k2) for i in range(N)]
    for j in range(1, N//2+1):
        CAP = 13
        i = (2 * j + 1) % N
        i = (i + N//2) % N - N//2
        C = points[abs(i)][0] if i else None
        steps = []
        det_exponent = 0
        det_leading = I
        for x, y in zip(xx, yy):
            if C is None:
                a, b = (x, y)
            else:
                a, b = (mul(sub(y, sh(S(C), 2)), x), mul(y, sub(x, sh(S(C), 2))))
            va, vb = (order(a), order(b))
            m = min(va, vb)
            det_exponent += abs(va - vb)
            det_leading = det_leading * a[va] * b[vb]
            steps.append((sh(a, -m), sh(b, -m)))
        # Products after scaling each step have no poles. Only the first
        # det_exponent//2 + 1 coefficients can affect the asserted limit.
        CAP = det_exponent // 2 + 1
        prod = ((S(1), S(0)), (S(0), S(1)))
        for i, (a, b) in enumerate(steps):
            a, b = (a[:CAP], b[:CAP])
            lead = a[0] if a[0] else b[0]
            a, b = (sc(lead.inv(), a), sc(lead.inv(), b))
            det_leading = det_leading / lead ** 2
            prod = mm(((sc(-1, b), sc(-1, a)), (b, S(0))), prod)
        T = add(prod[0][0], prod[1][1])
        vT = order(T)
        assert 2 * vT == det_exponent and T[vT] ** 2 == det_leading
        print(f'order {N}, residue {j}: trace order {vT}, determinant order {det_exponent}, ratio 1', flush=True)


if __name__ == "__main__":
    for level in (map(int, argv[1:]) if len(argv) > 1 else (11, 13)):
        assert level in (11, 13)
        verify(level)
