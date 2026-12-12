"""Verify the normalized trace limit on the doubled-order-eleven Tate family."""
from sympy.polys.fields import field
from sympy.polys.domains import QQ
F, t = field('t', QQ)
A = t ** 3 - 3 * t * t + 4 * t

class K:
    """The quadratic Tate parameter field, with v² = A*v - t."""
    __slots__ = ('a', 'b')

    def __init__(self, a=0, b=0):
        self.a = F(a)
        self.b = F(b)

    @classmethod
    def cast(cls, x):
        return x if isinstance(x, K) else K(x)

    def __add__(a, b):
        b = K.cast(b)
        return K(a.a + b.a, a.b + b.b)
    __radd__ = __add__

    def __neg__(a):
        return K(-a.a, -a.b)

    def __sub__(a, b):
        return a + -K.cast(b)

    def __rsub__(a, b):
        return K.cast(b) + -a

    def __mul__(a, b):
        b = K.cast(b)
        s = a.b * b.b
        return K(a.a * b.a - t * s, a.a * b.b + a.b * b.a + A * s)
    __rmul__ = __mul__

    def inv(a):
        norm = a.a * a.a + A * a.a * a.b + t * a.b * a.b
        return K((a.a + A * a.b) / norm, -a.b / norm)

    def __truediv__(a, b):
        return a * K.cast(b).inv()

    def __rtruediv__(a, b):
        return K.cast(b) * a.inv()

    def __pow__(a, n):
        if n < 0:
            return a.inv() ** (-n)
        v = K(1)
        while n:
            if n % 2:
                v = v * a
            a = a * a
            n //= 2
        return v

    def __eq__(a, b):
        b = K.cast(b)
        return a.a == b.a and a.b == b.b

    def __bool__(self):
        return bool(self.a) or bool(self.b)

    def __repr__(self):
        return f'{self.a} + {self.b}*v'
v = K(0, 1)
c = (v - 1) * t
b = v * c
b2 = (1 - c) ** 2 - 4 * b
b4 = -(1 - c) * b
b6 = b * b
b8 = -b ** 3
points = [None, (K(0), -b), (b, b * c), (c, b - c - c * c), (b * (b - c) / c ** 2, -b * (2 * b * b - b * c * c - 3 * b * c + c * c) / c ** 3), (-b * c * (b - c * c - c) / (b - c) ** 2, -b * (b ** 3 - 3 * b * b * c * c - 2 * b * b * c + b * c ** 4 + 3 * b * c ** 3 + b * c * c + c ** 5) / (b - c) ** 3)]
for x, y in points[1:]:
    assert y * y == 4 * x ** 3 + b2 * x * x + 2 * b4 * x + b6
CAP = 13
Z = K(0)
I = K(1)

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
    if i % 11 == 0:
        return H
    i = (i + 5) % 11 - 5
    x, y = points[abs(i)]
    y = y if i > 0 else -y
    den = sc(4, sq(sub(H, sh(S(x), 2))))
    return sub(sub(div(sq(sub(K_, sh(S(y), 3))), den), H), sh(S(b2 / 4 + x), 2))

def mm(M, N):
    return tuple((tuple((add(mul(M[i][0], N[0][j]), mul(M[i][1], N[1][j])) for j in range(2))) for i in range(2)))
xx = [scaled_x(-i, h, k) for i in range(11)]
yy = [scaled_x(-2 * i, h2, k2) for i in range(11)]
for j in range(1, 6):
    CAP = 13
    i = (2 * j + 1) % 11
    i = (i + 5) % 11 - 5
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
    print(f'order 11, residue {j}: trace order {vT}, determinant order {det_exponent}, ratio 1', flush=True)
