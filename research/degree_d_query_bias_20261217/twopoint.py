#!/usr/bin/env python3
"""Two-point (t = 2) degree-D tests and the multiplier-invariance check.

PROTOCOL.md covers t = 1.  This module adds the t >= 2 case, which the
multiplier-invariance lemma in NOTE.md shows is where the conjecture's whole
content lies.

For a multiplier c the test is f(x(kP), x(ckP)), and x(c k P) is just a
re-index of the orbit already in memory:
    x(mP) = xs[min(m mod N, N - m mod N) - 1].
"""
import numpy as np

import measure as Me

U = np.uint64


def xs_at(xs, m, N):
    """x(mP) for an array of indices m (m mod N != 0)."""
    mm = np.asarray(m, dtype=U) % U(N)
    mm = np.minimum(mm, U(N) - mm)
    return xs[(mm - U(1)).astype(np.int64)]


def pair_values(xs, c, N):
    """(u_k, v_k) = (x(kP), x(ckP)) for k = 1..M."""
    M = xs.size
    k = np.arange(1, M + 1, dtype=U)
    return xs, xs_at(xs, (U(c) * k) % U(N), N)


def bivariate_random(rng, D, p):
    """Random f(u,v) of total degree D as a list of (i, j, coeff), i+j <= D,
    with at least one monomial of total degree exactly D."""
    terms = [(i, j) for i in range(D + 1) for j in range(D + 1 - i)]
    coeffs = rng.integers(0, p, size=len(terms))
    out = [(i, j, int(c)) for (i, j), c in zip(terms, coeffs)]
    # force a top-degree monomial so deg f = D exactly
    out = [(i, j, c if (i, j) != (D, 0) else max(1, c)) for i, j, c in out]
    return out


def bivariate_lines(rng, D, p):
    """Product of D random lines a*u + b*v + d: the adapted family whose
    Bezout intersection with the correspondence curve is ~D*c^2."""
    out = [(0, 0, 1)]
    for _ in range(D):
        a, b, d = (int(rng.integers(1, p)), int(rng.integers(1, p)),
                   int(rng.integers(0, p)))
        new = {}
        for (i, j, c) in out:
            for (di, dj, dc) in ((1, 0, a), (0, 1, b), (0, 0, d)):
                key = (i + di, j + dj)
                new[key] = (new.get(key, 0) + c * dc) % p
        out = [(i, j, c) for (i, j), c in new.items() if c]
    return out


def bivariate_eval(f, u, v, p):
    """f(u, v) mod p, vectorised.  Powers are cached per variable."""
    du = max(i for i, _, _ in f)
    dv = max(j for _, j, _ in f)
    P = U(p)
    pu = [np.ones_like(u, dtype=U)]
    for _ in range(du):
        pu.append((pu[-1] * u.astype(U)) % P)
    pv = [np.ones_like(v, dtype=U)]
    for _ in range(dv):
        pv.append((pv[-1] * v.astype(U)) % P)
    acc = np.zeros_like(u, dtype=U)
    for i, j, c in f:
        if c:
            acc = (acc + U(c) * ((pu[i] * pv[j]) % P)) % P
    return acc


def two_point_stats(f, xs, c, N, chi, p):
    u, v = pair_values(xs, c, N)
    val = bivariate_eval(f, u, v, p)
    zeros = int((val == 0).sum())
    half = chi[val]
    return {"zeros_half_range": zeros, "Z": Me.peak_Z(half, N),
            "n_plus": int((half == 1).sum()),
            "n_minus": int((half == -1).sum())}
