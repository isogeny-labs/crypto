#!/usr/bin/env python3
"""
verify_tts.py — native algebraic checks for the theorem of the square on the
Jacobians of explicit plane cubics, corresponding to TheoremOfTheSquare.lean.

Corresponding Lean declarations (namespace `TheoremOfTheSquare`):

  (1) theoremOfTheSquare:            t_x^*L ⊗ t_y^*L ≅ t_{x+y}^*L ⊗ L
  (2) theoremOfTheSquare_twoTorsion: x ∈ J[2] ⟹ (t_x^*L)^{⊗2} ≅ L^{⊗2}
  (3) theoremOfTheSquare_fixes_iff:  t_x^*L ≅ L ↔ x = 0 (trivial stabilizer)

  geometry input: deltaIsHomomorphismAx (axiom): δ_L(x) = t_x^*L ⊗ L^{-1}
  is a homomorphism;  structure: translationStabilizer is a subgroup.

Model.  A plane cubic in Weierstrass form over F_p,

      y² = x³ + a·x² + b·x + c        (homogenised: Y²Z = X³ + aX²Z + bXZ² + cZ³),

with J = C(F_p) ∪ {O}, O the point at infinity, and the chord–tangent group
law (origin O).  Line bundles on J are divisor classes; two divisors are
linearly equivalent iff their Abel–Jacobi invariants agree, where the
Abel–Jacobi invariant of D = Σ n_i·P_i is the group-law sum Σ n_i·P_i ∈ J.
For L = O(P) of degree 1:

      t_x^*L = O(P − x),      δ_L(x) = O(−x),

so (1) becomes  −(x+y) = (−x) + (−y)  under the geometric law, (2) becomes
2x = O, and (3) becomes x = O.  The checks below route every identity
through the chord–tangent law, so they verify that the geometric law on the
curve implements the algebraic identities.

Curves over F_1009 (p prime, p ≡ 1 mod 4):

  C1: y² = x³ + 1           smooth  (Δ ≠ 0)
  C2: y² = x³ + x + 1       smooth  (Δ ≠ 0)
  C3: y² = x³ + x²          degenerate: node at (0,0); the identities are
                           checked on the smooth locus (C minus {(0,0)}),
                           which is a group with origin O.

Deterministic sampling (fixed seed).  Exit status is nonzero iff any check
fails.
"""

import math
import random
import sys

P = 1009           # finite field F_p
SEED = 20261218    # deterministic sampling
SAMPLES = 400      # random samples per identity per curve

# (name, coefficients (a, b, c) of y^2 = x^3 + a x^2 + b x + c, expect_smooth)
CURVES = [
    ("C1: y^2 = x^3 + 1", (0, 0, 1), True),
    ("C2: y^2 = x^3 + x + 1", (0, 1, 1), True),
    ("C3: y^2 = x^3 + x^2 (degenerate, node at (0,0))", (1, 0, 0), False),
]

O = "O"  # point at infinity: origin of the chord-tangent group law

# ---------------------------------------------------------------- arithmetic

def inv(n: int) -> int:
    return pow(n % P, P - 2, P)

def fval(x: int, cf) -> int:
    a, b, c = cf
    return (x * x * x + a * x * x + b * x + c) % P

def on_curve(pt, cf) -> bool:
    if pt == O:
        return True
    x, y = pt
    return (y * y - fval(x, cf)) % P == 0

def is_prime(n: int) -> bool:
    if n < 2:
        return False
    for d in range(2, int(math.isqrt(n)) + 1):
        if n % d == 0:
            return False
    return True

def sqrt_mod(a: int):
    """Square root mod P (Tonelli–Shanks); None if a is not a QR."""
    a %= P
    if a == 0:
        return 0
    if pow(a, (P - 1) // 2, P) != 1:
        return None
    if P % 4 == 3:
        return pow(a, (P + 1) // 4, P)
    q, s = P - 1, 0
    while q % 2 == 0:
        q //= 2
        s += 1
    z = next(g for g in range(2, P) if pow(g, (P - 1) // 2, P) == P - 1)
    m, c = s, pow(z, q, P)
    t, r = pow(a, q, P), pow(a, (q + 1) // 2, P)
    while t != 1:
        i, t2 = 0, t
        while t2 != 1:
            t2 = t2 * t2 % P
            i += 1
        b = pow(c, 2 ** (m - i - 1), P)
        m, c, t, r = i, b * b % P, t * b % P * b % P, r * b % P
    return r

def curve_points(cf):
    """Affine points of y^2 = f(x) over F_p."""
    pts = []
    for x in range(P):
        rhs = fval(x, cf)
        if rhs == 0:
            pts.append((x, 0))
        else:
            s = sqrt_mod(rhs)
            if s is not None:
                pts.append((x, s))
                pts.append((x, (P - s) % P))
    return pts

def singular_points(cf):
    """Affine singular points: Fy = 2y = 0 and Fx = -(3x^2 + 2ax + b) = 0.
    The point at infinity of a Weierstrass cubic is always smooth."""
    a, b, _ = cf
    return [(x, 0) for x in range(P)
            if (3 * x * x + 2 * a * x + b) % P == 0 and fval(x, cf) == 0]

# ------------------------------------------------------------- group law

def neg(pt):
    return O if pt == O else (pt[0], (P - pt[1]) % P)

def add(p1, p2, cf):
    """Chord–tangent addition on y^2 = x^3 + a x^2 + b x + c, origin O."""
    if p1 == O:
        return p2
    if p2 == O:
        return p1
    a, b, _ = cf
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2:
        if (y1 + y2) % P == 0:
            return O                      # vertical line: P + (-P) = O,
                                           # and 2-torsion points double to O
        lam = (3 * x1 * x1 + 2 * a * x1 + b) * inv(2 * y1) % P   # tangent
    else:
        lam = (y2 - y1) * inv(x2 - x1) % P                        # chord
    nu = (y1 - lam * x1) % P
    x3 = (lam * lam - a - x1 - x2) % P
    y3 = (lam * x3 + nu) % P            # third intersection R = (x3, y3)
    return (x3, (P - y3) % P)           # P + Q = -R (reflection in the x-axis)

def third_point(p1, p2, cf):
    """Third intersection of the line through p1, p2 with the curve
    (p1 == p2 means the tangent at p1); O for vertical lines; None if both
    points are at infinity."""
    if p1 == O or p2 == O:
        other = p2 if p1 == O else p1
        return None if other == O else neg(other)
    a, b, _ = cf
    x1, y1 = p1
    x2, y2 = p2
    if p1 == p2:
        if y1 == 0:
            return O                          # vertical tangent at 2-torsion
        lam = (3 * x1 * x1 + 2 * a * x1 + b) * inv(2 * y1) % P
    elif x1 == x2:
        return O                              # vertical chord
    else:
        lam = (y2 - y1) * inv(x2 - x1) % P
    nu = (y1 - lam * x1) % P
    x3 = (lam * lam - a - x1 - x2) % P
    y3 = (lam * x3 + nu) % P
    return (x3, y3)

# ----------------------------------------------------------------- tally

class Tally:
    def __init__(self):
        self.counts = {}

    def record(self, cat: str, ok: bool):
        if cat not in self.counts:
            self.counts[cat] = [0, 0]
        self.counts[cat][0 if ok else 1] += 1

    def get(self, cat):
        return self.counts.get(cat, [0, 0])

    def totals(self):
        return (sum(v[0] for v in self.counts.values()),
                sum(v[1] for v in self.counts.values()))

# ------------------------------------------------------------ per-curve run

NODE = (0, 0)  # singular point of the degenerate cubic C3

def check_curve(name, cf, expect_smooth, rng, tally):
    print(f"\n== {name} over F_{P} ==")
    pts = curve_points(cf)
    sing = singular_points(cf)
    locus = [p for p in pts if p not in sing] + [O]   # smooth locus with O

    # -- structure ---------------------------------------------------------
    if expect_smooth:
        tally.record("smoothness: no singular points", len(sing) == 0)
        n = len(pts) + 1
        tally.record("Hasse bound |#C(F_p) - (p+1)| <= 2 sqrt(p)",
                     abs(n - (P + 1)) <= int(2 * math.sqrt(P)))
        print(f"  #C(F_p) = {n} affine {len(pts)} + 1 at infinity; "
              f"singular points: none (as expected)")
    else:
        tally.record("degenerate: singular locus is exactly the node (0,0)",
                     sing == [NODE])
        print(f"  #C(F_p) = {len(pts) + 1} points; singular locus: {sing} "
              f"(expected [(0, 0)])")
        print("  identities below are checked on the smooth locus "
              "(node excluded, origin O included)")

    # -- group law: deterministic branch coverage ---------------------------
    for p in locus:
        if p == O:
            continue                      # tangent at O: line at infinity
        # tangent at every point: third intersection on the curve, and
        # p + p + R = O
        R = third_point(p, p, cf)
        ok = R is not None and on_curve(R, cf) and (expect_smooth or R != NODE)
        tally.record("geometry: tangent third intersection on curve", ok)
        tally.record("geometry: p + p + R = O (collinearity)",
                     ok and add(add(p, p, cf), R, cf) == O)
        if p != O:
            # line O-p is vertical: it meets the curve again at -p
            tally.record("geometry: line O-p meets curve again at -p",
                         third_point(O, p, cf) == neg(p))
            # vertical line through p and -p: third intersection is O
            tally.record("geometry: vertical line p, -p, O collinear",
                         add(add(p, neg(p), cf), O, cf) == O
                         and add(p, neg(p), cf) == O)
    tally.record("group law: identity O is two-sided",
                 all(add(p, O, cf) == p and add(O, p, cf) == p for p in locus))

    # -- group law: random samples ------------------------------------------
    for _ in range(SAMPLES):
        p = rng.choice(locus)
        q = rng.choice(locus)
        r = rng.choice(locus)
        s = add(p, q, cf)
        tally.record("group law: closure (sum is a point of C)",
                     on_curve(s, cf) and (expect_smooth or s != NODE))
        tally.record("group law: commutativity",
                     add(p, q, cf) == add(q, p, cf))
        tally.record("group law: associativity",
                     add(add(p, q, cf), r, cf) == add(p, add(q, r, cf), cf))
        R = third_point(p, q, cf)
        if R is not None:
            ok = on_curve(R, cf) and (expect_smooth or R != NODE)
            tally.record("geometry: chord third intersection on curve", ok)
            tally.record("geometry: p + q + R = O (collinearity)",
                         ok and add(add(p, q, cf), R, cf) == O)

    # -- (1) theorem of the square -------------------------------------------
    # L = O(Pp) of degree 1.  Then
    #   t_x^*L ⊗ t_y^*L  = O(2P - x - y)   (AJ: P+P+(-x)+(-y))
    #   t_{x+y}^*L ⊗ L   = O(2P - (x+y))   (AJ: P+P+(-(x+y)))
    # Equality of the two Abel–Jacobi invariants is the identity; both sides
    # are computed through different routes in the geometric group law.
    for _ in range(SAMPLES):
        Pp = rng.choice(locus)
        x = rng.choice(locus)
        y = rng.choice(locus)
        lhs = add(add(Pp, Pp, cf), add(neg(x), neg(y), cf), cf)
        rhs = add(add(Pp, Pp, cf), neg(add(x, y, cf)), cf)
        tally.record("(1) square identity: AJ of both sides agree", lhs == rhs)
    # delta map homomorphism (the geometric input of the Lean axiom):
    # δ_L(x) = O(-x), so δ(x+y) = δ(x) ⊗ δ(y) reads -(x+y) = (-x) + (-y).
    for _ in range(SAMPLES):
        x = rng.choice(locus)
        y = rng.choice(locus)
        tally.record("delta map: -(x+y) = (-x)+(-y) [deltaIsHomomorphismAx]",
                     neg(add(x, y, cf)) == add(neg(x), neg(y), cf))
    # corruption control: flipping the sign of y on the left side changes the
    # Abel–Jacobi invariant by 2y, so it must be detected whenever y is not
    # 2-torsion.
    for _ in range(SAMPLES):
        Pp = rng.choice(locus)
        x = rng.choice(locus)
        y = rng.choice(locus)
        if add(y, y, cf) == O:
            continue                      # corrupted side agrees by accident
        corrupted = add(add(Pp, Pp, cf), add(neg(x), y, cf), cf)
        rhs = add(add(Pp, Pp, cf), neg(add(x, y, cf)), cf)
        tally.record("corruption control: sign flip detected", corrupted != rhs)

    # -- (2) two-torsion square ------------------------------------------------
    two_torsion = [p for p in locus if add(p, p, cf) == O]
    tally.record("(2) J[2] nonempty (contains O)", len(two_torsion) >= 1)
    for t in two_torsion:
        for _ in range(64):
            Pp = rng.choice(locus)
            lhs = add(add(Pp, Pp, cf), add(neg(t), neg(t), cf), cf)
            rhs = add(Pp, Pp, cf)
            tally.record("(2) x in J[2]: (t_x^*L)^2 = L^2", lhs == rhs)
    # negative control: off J[2] the identity fails for every L (the gap is
    # 2x ≠ O, independent of Pp).
    for _ in range(SAMPLES):
        x = rng.choice(locus)
        if add(x, x, cf) == O:
            continue
        Pp = rng.choice(locus)
        lhs = add(add(Pp, Pp, cf), add(neg(x), neg(x), cf), cf)
        rhs = add(Pp, Pp, cf)
        tally.record("(2) corruption control: fails off J[2]", lhs != rhs)
    print(f"  J[2] = {two_torsion}")

    # -- (3) fixed points: t_x^*L ≅ L ↔ x = O, exhaustive over J --------------
    # t_x^*L = O(Pfix - x) ≅ L = O(Pfix) iff the AJ invariants agree iff
    # Pfix + (-x) = Pfix iff x = O.  This is the trivial-stabilizer
    # hypothesis of theoremOfTheSquare_fixes_iff in the model.
    Pfix = rng.choice(locus)
    fixes = set()
    for x in locus:
        ok = add(Pfix, neg(x), cf) == Pfix
        if ok:
            fixes.add(x)
        tally.record("(3) t_x^*L ≅ L ↔ x = O (exhaustive)", ok == (x == O))
    tally.record("(3) stabilizer of L is {O} [translationStabilizer = ⊥]",
                 fixes == {O})
    print(f"  stabilizer of L = O(Pfix): {sorted(map(str, fixes))} (expected ['O'])")

def main():
    print("verify_tts.py — theorem of the square: native algebraic checks")
    print(f"Lean file: TheoremOfTheSquare.lean (namespace TheoremOfTheSquare)")
    print("Corresponding declarations:")
    print("  (1) theoremOfTheSquare            t_x^*L ⊗ t_y^*L ≅ t_{x+y}^*L ⊗ L")
    print("  (2) theoremOfTheSquare_twoTorsion x ∈ J[2]: (t_x^*L)^{⊗2} ≅ L^{⊗2}")
    print("  (3) theoremOfTheSquare_fixes_iff  t_x^*L ≅ L ↔ x = 0")
    print("  input: deltaIsHomomorphismAx (axiom);  structure: translationStabilizer")
    print(f"field: F_{P} (prime: {is_prime(P)}), seed: {SEED}, "
          f"samples per identity: {SAMPLES}")

    tally = Tally()
    rng = random.Random(SEED)
    for name, cf, expect_smooth in CURVES:
        check_curve(name, cf, expect_smooth, rng, tally)

    print("\n== results ==")
    total_p = total_f = 0
    for cat, (p, f) in tally.counts.items():
        status = "PASS" if f == 0 else "FAIL"
        print(f"  [{status}] {cat}: {p} passed, {f} failed")
        total_p += p
        total_f += f
    print(f"\nTOTALS: {total_p} passed, {total_f} failed")
    print("\nRemaining assumptions (enumerated in TheoremOfTheSquare.lean):")
    print("  - axiom deltaIsHomomorphismAx: the Mumford delta map is a")
    print("    homomorphism (theorem of the cube + seesaw).  Checked natively")
    print("    above on the three curves via the chord-tangent law.")
    print("  - hypothesis translationStabilizer = ⊥ in (3): automatic in the")
    print("    model (δ_L(x) = O(-x) injective); verified exhaustively above.")
    print("  - ambient data (J as chord-tangent group, B as Picard group,")
    print("    translation action with t_0 = id and functoriality) are context.")
    if total_f:
        print("\nEXIT: FAIL")
        return 1
    print("\nEXIT: PASS")
    return 0

if __name__ == "__main__":
    sys.exit(main())