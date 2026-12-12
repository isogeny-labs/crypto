"""Exercise the combinatorial cancellations with synthetic Laurent coefficients."""

from random import Random
PRIME = 65537
rng = Random(1093)

def add(x, y):
    out = x.copy()
    for k, v in y.items():
        out[k] = (out.get(k, 0) + v) % PRIME
    return {k: v for k, v in out.items() if v}

def neg(x):
    return {k: -v % PRIME for k, v in x.items()}

def mul(x, y):
    out = {}
    for i, a in x.items():
        for j, b in y.items():
            if i + j <= 5:
                out[i + j] = (out.get(i + j, 0) + a * b) % PRIME
    return {k: v for k, v in out.items() if v}

def trace(q):
    a, b, c, d = ({0: 1}, {}, {}, {0: 1})
    for t in q:
        a, b, c, d = (neg(add(a, mul(t, c))), neg(add(b, mul(t, d))), a, b)
    return add(a, d)

def test(n, j, branch):
    d = (2 * j + 1) % n
    if d in (1, n - 1):
        return
    h = n // 2
    if branch == 'origin':
        shift = 0

        def f(a):
            a %= n
            if a in (1, n - 1):
                return -1
            if a in (d, -d % n):
                return 2 if 2 * d % n == 0 else 1
            return 0
        vals = [f(2 * i) - f(i) for i in range(n)]
    elif branch == 'other_two_torsion':
        shift = 0

        def f(a):
            a %= n
            if a in (1, n - 1):
                return -1
            if a in (d, -d % n):
                return 2 if 2 * d % n == 0 else 1
            return 0
        vals = [f(2 * i) for i in range(n)]
    else:
        assert n % 2 == 0
        shift = 1

        def f(a):
            a %= n
            if a in (1, n - 1):
                return -1
            if a in (d, -d % n):
                return 2 if 2 * d % n == 0 else 1
            return 0
        vals = [f(1 - 2 * i) for i in range(n)]
    entries = [None] * n
    for i, m in enumerate(vals):
        if entries[i] is not None:
            continue
        k = (shift - i) % n
        if i == k:
            m0 = {e: rng.randrange(1, PRIME) for e in range(m, 6) if e % 2 == 0}
        else:
            m0 = {e: rng.randrange(1, PRIME) for e in range(m, 6)}
        if i == 0 and branch == 'origin':
            m0[0] = 4 if d == 0 else 1
        entries[i] = m0
        entries[k] = {e: a * (-1) ** (e % 2) % PRIME for e, a in m0.items()}
    t = trace(entries)
    assert all((e >= 0 for e in t)), (n, j, branch, vals, t)
for n in range(3, 45):
    for j in range(n):
        for branch in ('origin', 'other_two_torsion') + (('odd_branch',) if n % 2 == 0 else ()):
            test(n, j, branch)
print('all branch matching tests passed')
