#!/usr/bin/env python3
"""Exact F_p elliptic-curve arithmetic for the degree-D query-bias sweep.

Every product is taken in uint64; this is exact only while p^2 < 2^64, which
the entry points assert (p < 2^31 here, so p^2 < 2^62).

Frozen 2026-12-17 with PROTOCOL.md.  No part of this file is an attack: every
routine needs the discrete log of every point it touches, by construction.
"""
import numpy as np

U = np.uint64


def _u(x):
    return np.asarray(x, dtype=U)


def mulmod(a, b, p):
    return (_u(a) * _u(b)) % U(p)


def powmod(a, e, p):
    """Vectorised a**e mod p for non-negative integer e."""
    r = np.ones_like(_u(a))
    b = _u(a) % U(p)
    e = int(e)
    while e:
        if e & 1:
            r = (r * b) % U(p)
        b = (b * b) % U(p)
        e >>= 1
    return r


def inv(a, p):
    """Vectorised modular inverse; 0 maps to 0."""
    return powmod(a, p - 2, p)


def qr_table(p):
    """chi(v) for every v in F_p as int8: +1 square, -1 non-square, 0 at v=0."""
    assert p % 2 == 1
    t = np.full(p, -1, dtype=np.int8)
    k = np.arange(1, (p + 1) // 2, dtype=U)
    t[(k * k) % U(p)] = 1
    t[0] = 0
    return t


def curve_order(p, a, b, chi):
    """#E(F_p) = p + 1 + sum_x chi(x^3 + a x + b), from the table chi."""
    x = np.arange(p, dtype=U)
    rhs = (((x * x) % U(p) * x) % U(p) + U(a % p) * x + U(b % p)) % U(p)
    return int(p) + 1 + int(chi[rhs].sum(dtype=np.int64))


def is_prime(n):
    if n < 2:
        return False
    for q in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % q == 0:
            return n == q
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for q in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        x = pow(q, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def largest_prime_below(n):
    m = n - 1 | 1
    while not is_prime(m):
        m -= 2
    return m


def first_generator(p, a, b, chi):
    """Smallest x with a square root of x^3+ax+b; y the smaller root."""
    for x in range(p):
        v = (x * x % p * x + a * x + b) % p
        if v == 0:
            continue
        if chi[v] != 1:
            continue
        y = int(powmod(np.array([v], dtype=U), (p + 1) // 4, p)[0]) if p % 4 == 3 \
            else _tonelli(v, p)
        if y * y % p != v:
            continue
        return (x, min(y, p - y))
    raise RuntimeError("no generator found")


def _tonelli(v, p):
    q, s = p - 1, 0
    while q % 2 == 0:
        q //= 2
        s += 1
    z = 2
    while pow(z, (p - 1) // 2, p) != p - 1:
        z += 1
    m, c, t, r = s, pow(z, q, p), pow(v, q, p), pow(v, (q + 1) // 2, p)
    while t != 1:
        i, t2 = 0, t
        while t2 != 1:
            t2 = t2 * t2 % p
            i += 1
        bb = pow(c, 1 << (m - i - 1), p)
        m, c = i, bb * bb % p
        t = t * c % p
        r = r * bb % p
    return r


def add_affine_vec(x1, y1, x2, y2, p):
    """Vectorised chord addition.  Caller guarantees x1 != x2 everywhere."""
    num = (_u(y2) + U(p) - _u(y1)) % U(p)
    den = (_u(x2) + U(p) - _u(x1)) % U(p)
    lam = (num * inv(den, p)) % U(p)
    x3 = (lam * lam % U(p) + U(2 * p) - _u(x1) - _u(x2)) % U(p)
    y3 = (lam * ((_u(x1) + U(p) - x3) % U(p)) % U(p) + U(p) - _u(y1)) % U(p)
    return x3, y3


def add_scalar(px, py, qx, qy, p, a):
    """One affine addition on Python ints; handles doubling and identity."""
    if px is None:
        return qx, qy
    if qx is None:
        return px, py
    if px == qx:
        if (py + qy) % p == 0:
            return None, None
        lam = (3 * px * px + a) * pow(2 * py, p - 2, p) % p
    else:
        lam = (qy - py) * pow(qx - px, p - 2, p) % p
    rx = (lam * lam - px - qx) % p
    ry = (lam * (px - rx) - py) % p
    return rx, ry


def orbit_x(p, a, b, gen, count, small=1 << 16, progress=None):
    """x(kP) for k = 1..count as uint32, by a two-level outer sum.

    Small steps i*P for i < `small` and giant steps (j*small)*P are built
    sequentially; every remaining point is one vectorised chord addition of a
    small step onto a giant step.  PROTOCOL.md section 8 argues x1 != x2 holds
    for every pair this reaches, so no doubling branch is needed in the
    vectorised path.
    """
    assert p < (1 << 31), "uint64 products would overflow"
    small = min(small, count + 1)
    out = np.zeros(count + 1, dtype=np.uint32)

    sx = np.zeros(small, dtype=U)
    sy = np.zeros(small, dtype=U)
    cx, cy = None, None
    for i in range(1, small):
        cx, cy = add_scalar(cx, cy, gen[0], gen[1], p, a) if i > 1 else gen
        sx[i], sy[i] = cx, cy
        if i <= count:
            out[i] = cx
    # cx,cy is now (small-1)*P; one more step gives the giant stride.
    gx, gy = add_scalar(cx, cy, gen[0], gen[1], p, a)
    stride_x, stride_y = gx, gy

    # Block 0 carries k = 1..small-1 (k = 0 is the identity), every later
    # block carries `small` values, so coverage is (small-1)+(ngiant-1)*small.
    ngiant = (count + small) // small
    jx, jy = stride_x, stride_y
    idx = np.arange(1, small, dtype=np.int64)
    for j in range(1, ngiant):
        base = j * small
        if base <= count:
            out[base] = jx
        take = min(small - 1, count - base)
        if take > 0:
            rx, _ = add_affine_vec(sx[1:take + 1], sy[1:take + 1],
                                   np.full(take, jx, dtype=U),
                                   np.full(take, jy, dtype=U), p)
            out[base + idx[:take]] = rx.astype(np.uint32)
        if progress and j % progress == 0:
            print("    giant %d/%d" % (j, ngiant), flush=True)
        jx, jy = add_scalar(jx, jy, stride_x, stride_y, p, a)
    return out[1:]
