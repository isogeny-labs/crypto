#!/usr/bin/env python3
"""Degree-D algebraic query bias: statistic, test families and matched null.

Implements PROTOCOL.md sections 3, 5 and 6.  Frozen 2026-12-17.
"""
import numpy as np

import ecarith as E

U = np.uint64


# ----------------------------------------------------------- polynomials

def poly_mulmod(f, g, p):
    r = [0] * (len(f) + len(g) - 1)
    for i, a in enumerate(f):
        if a:
            for j, b in enumerate(g):
                r[i + j] = (r[i + j] + a * b) % p
    return r


def poly_gcd(f, g, p):
    f = [c % p for c in f]
    g = [c % p for c in g]
    while True:
        while g and g[-1] == 0:
            g.pop()
        if not g:
            break
        inv = pow(g[-1], p - 2, p)
        while len(f) >= len(g):
            while f and f[-1] == 0:
                f.pop()
            if len(f) < len(g):
                break
            c = f[-1] * inv % p
            off = len(f) - len(g)
            for i, b in enumerate(g):
                f[off + i] = (f[off + i] - c * b) % p
        f, g = g, f
    while f and f[-1] == 0:
        f.pop()
    return f


def is_squarefree(f, p):
    """f given low-to-high; monic of degree D = len(f)-1."""
    d = len(f) - 1
    df = [(i * f[i]) % p for i in range(1, d + 1)]
    while df and df[-1] == 0:
        df.pop()
    if not df:
        return False
    return len(poly_gcd(list(f), df, p)) == 1


def horner(f, x, p):
    """Vectorised f(x) mod p for f low-to-high, monic degree D."""
    d = len(f) - 1
    acc = np.full(x.shape, f[d] % p, dtype=U)
    P = U(p)
    xx = x.astype(U)
    for i in range(d - 1, -1, -1):
        acc = (acc * xx + U(f[i] % p)) % P
    return acc


# ----------------------------------------------------------- test families

def random_squarefree(rng, D, p, tries=400):
    for _ in range(tries):
        f = [int(c) for c in rng.integers(0, p, size=D)] + [1]
        if is_squarefree(f, p):
            return f
    raise RuntimeError("no squarefree f of degree %d" % D)


def cyclotomic_like(D, p):
    f = [0] * (D + 1)
    f[0], f[D] = (-1) % p, 1
    if is_squarefree(f, p):
        return f
    f = [0] * (D + 1)
    f[0], f[1], f[D] = (-1) % p, (-1) % p, 1
    return f


def factor_base_poly(rng, D, xs, p):
    """prod (x - x(a_i P)) over D distinct orbit indices: the degree-D
    'abscissa lies in this factor base' test of index calculus."""
    idx = rng.choice(len(xs), size=D, replace=False)
    f = [1]
    for i in idx:
        f = poly_mulmod(f, [(-int(xs[i])) % p, 1], p)
    return f


# ----------------------------------------------------------- statistic

def chi_sequence(f, xs, chi, p):
    """c_k = chi(f(x(kP))) for k = 1..M as int8."""
    return chi[horner(f, xs, p)]


def full_from_half(half, N):
    """Mirror k -> N-k; index 0 (the identity) contributes 0."""
    M = half.size
    assert 2 * M + 1 == N
    c = np.zeros(N, dtype=np.int8)
    c[1:M + 1] = half
    c[M + 1:] = half[::-1]
    return c


def peak_Z(half, N, work=None):
    """max_{j != 0} |S(j)| / sqrt(N)."""
    c = full_from_half(half, N).astype(np.float64)
    F = np.fft.rfft(c)
    return float(np.abs(F[1:]).max() / np.sqrt(N))


def null_Z(rng, half, N):
    """Permutation null: reshuffle the observed half-sequence, so the counts
    of +1, -1 and 0 and the k <-> N-k symmetry are matched exactly."""
    return peak_Z(rng.permutation(half), N)


def positive_control(N):
    """Symmetric log-aware predicate with a known low-frequency peak:
    +1 when min(k, N-k) < N/4, else -1.  Proves detection power."""
    M = (N - 1) // 2
    k = np.arange(1, M + 1)
    return np.where(k < N / 4, 1, -1).astype(np.int8)
