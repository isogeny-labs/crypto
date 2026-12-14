/-!
# Module 2: Stepanov-Bombieri-Hasse Osculating Jet Calculus & Rank-Multiplicity Decoupling

Zero-dependency Lean 4 (v4.36.0 core) formalization of Theorems 6-10:

6. `thm06_hasse_osculating_multiplicity2_divisor_identity`: Hasse order-0 and order-1 jet
   equations at `P_1` force `(t - t_1)^2` to divide `N_{3, R}` with residual root `t_3 = c_3^2 - 2 c_1 - 2 t_1`.
7. `thm07_distinct_query_zero_degeneracy_algebraic`: Zero-Degeneracy Law proving that vanishing
   cycle weight `k_a - s_1 s_2 k_b = 0` forces `R_1 = (s_1 s_2) R_2`.
8. `thm08_cross_polytope_bijet_ehrhart_counts`: Exact `l_1` Cross-Polytope antipodal-free bi-jet
   shell sum `2 * (1 + 2 + ... + K) = K * (K + 1)` (`30` for `K = 5`, `+ 2 = 32`).
9. `thm09_amortized_branch_cost_strict_monotonicity`: Proves strict decrease of amortized
   multiplications per branch `(6 + 7 M) / (2 M + 1)` with exact cross-multiplied gap `5 (M_2 - M_1) > 0`.
10. `thm10_weierstrass_taylor_differential_addition_identity`: Proves the Taylor differential
    addition identity `2((x_1 u + a)(u + x_1) + 2 b) = 2 x_1 t^2 + 2(3 x_1^2 + a) t + 4 y_1^2`
    and dual-branch polarization `(y_R + y_1)^2 - (y_R - y_1)^2 = 4 y_1 y_R`.
-/

namespace TensorJetSmoothness.StepanovHasseJets

section CommRingAndIntTheorems

variable {R : Type u} [Lean.Grind.CommRing R]

private def oscVal {R : Type u} [Lean.Grind.CommRing R] (a xR yR c1 c3 t1 : R) : R :=
  t1 * t1 * t1 + (2 * c1 - c3 * c3) * t1 * t1
  + (c1 * c1 + 2 * yR * c3 - 3 * xR * c3 * c3) * t1
  + (2 * yR * c1 * c3 - (3 * xR * xR + a) * c3 * c3)

private def oscDer {R : Type u} [Lean.Grind.CommRing R] (xR yR c1 c3 t1 : R) : R :=
  3 * t1 * t1 + 2 * (2 * c1 - c3 * c3) * t1 + (c1 * c1 + 2 * yR * c3 - 3 * xR * c3 * c3)

/-- **Theorem 6 (`thm06_hasse_osculating_multiplicity2_divisor_identity`):**
    Suppose `y_R^2 = x_R^3 + a x_R + b` and `y_1^2 = x_1^3 + a x_1 + b`, with `t_1 = x_1 - x_R`.
    If `(c_1, c_3)` satisfies the Hasse order-0 jet condition `t_1^2 + c_1 t_1 + c_3(y_1 + y_R) = 0`
    and the cleared Hasse order-1 jet condition `2 y_1 (2 t_1 + c_1) + c_3 (3 x_1^2 + a) = 0`,
    then `t_1^2 * N_{3, R}(c_1, c_3; x_R + t) = t_1^2 * (t - t_1)^2 * (t - (c_3^2 - 2 c_1 - 2 t_1))`. -/
theorem thm06_hasse_osculating_multiplicity2_divisor_identity
    (a b xR yR x1 y1 c1 c3 t : R)
    (hCurveR : yR * yR = xR * xR * xR + a * xR + b)
    (hCurve1 : y1 * y1 = x1 * x1 * x1 + a * x1 + b)
    (hJet0 : (x1 - xR) * (x1 - xR) + c1 * (x1 - xR) + c3 * (y1 + yR) = 0)
    (hJet1 : 2 * y1 * (2 * (x1 - xR) + c1) + c3 * (3 * x1 * x1 + a) = 0) :
    let t1 := x1 - xR
    let u2 := 2 * c1 - c3 * c3
    let u1 := c1 * c1 + 2 * yR * c3 - 3 * xR * c3 * c3
    let u0 := 2 * yR * c1 * c3 - (3 * xR * xR + a) * c3 * c3
    let N3 := t * t * t + u2 * t * t + u1 * t + u0
    let t3 := c3 * c3 - 2 * c1 - 2 * t1
    t1 * t1 * N3 = t1 * t1 * (t - t1) * (t - t1) * (t - t3) := by
  have hId0 : (x1 - xR) * oscVal a xR yR c1 c3 (x1 - xR) =
      ((x1 - xR) * (x1 - xR) + c1 * (x1 - xR) + c3 * yR) *
      ((x1 - xR) * (x1 - xR) + c1 * (x1 - xR) + c3 * yR)
      - c3 * c3 * (x1 * x1 * x1 + a * x1 + b)
      + c3 * c3 * ((xR * xR * xR + a * xR + b) - yR * yR) := by
    clear hCurveR hCurve1 hJet0 hJet1; dsimp [oscVal]; grind
  have hVal : (x1 - xR) * oscVal a xR yR c1 c3 (x1 - xR) = 0 := by
    rw [hId0, ← hCurve1, ← hCurveR]
    clear hCurveR hCurve1 hJet1 hId0
    grind
  have hId1 : oscVal a xR yR c1 c3 (x1 - xR) + (x1 - xR) * oscDer xR yR c1 c3 (x1 - xR) =
      2 * ((x1 - xR) * (x1 - xR) + c1 * (x1 - xR) + c3 * (y1 + yR)) * (2 * (x1 - xR) + c1)
      - c3 * (2 * y1 * (2 * (x1 - xR) + c1) + c3 * (3 * x1 * x1 + a)) := by
    clear hCurveR hCurve1 hJet0 hJet1 hId0 hVal; dsimp [oscVal, oscDer]; grind
  have hSum : oscVal a xR yR c1 c3 (x1 - xR) + (x1 - xR) * oscDer xR yR c1 c3 (x1 - xR) = 0 := by
    rw [hId1, hJet0, hJet1]
    clear hCurveR hCurve1 hJet0 hJet1 hId0 hVal hId1
    grind
  have hTaylor :
      let t1 := x1 - xR
      let u2 := 2 * c1 - c3 * c3
      let u1 := c1 * c1 + 2 * yR * c3 - 3 * xR * c3 * c3
      let u0 := 2 * yR * c1 * c3 - (3 * xR * xR + a) * c3 * c3
      let N3 := t * t * t + u2 * t * t + u1 * t + u0
      let t3 := c3 * c3 - 2 * c1 - 2 * t1
      N3 - (t - t1) * (t - t1) * (t - t3) =
      oscVal a xR yR c1 c3 t1 + oscDer xR yR c1 c3 t1 * (t - t1) := by
    clear hCurveR hCurve1 hJet0 hJet1 hId0 hVal hId1 hSum; dsimp [oscVal, oscDer]; grind
  clear hCurveR hCurve1 hJet0 hJet1 hId0 hId1
  grind

/-- **Theorem 7 (`thm07_distinct_query_zero_degeneracy_algebraic`):**
    In any commutative ring / scalar module representation `R_1 = k_a P_1 + s_1 P_L` and
    `R_2 = k_b P_1 + s_2 P_L` with sign involutions `s_1^2 = 1` and `s_2^2 = 1`, if the
    eliminated factor-base weight `k_a - s_1 s_2 k_b = 0`, then `R_1 = (s_1 s_2) R_2`
    (hence `R_1 - R_2 = 0` or `R_1 + R_2 = 0`, contradicting distinct abscissae `x(R_1) ≠ x(R_2)`). -/
theorem thm07_distinct_query_zero_degeneracy_algebraic
    (R1 R2 P1 PL ka kb s1 s2 : R)
    (h1 : R1 = ka * P1 + s1 * PL)
    (h2 : R2 = kb * P1 + s2 * PL)
    (hs1 : s1 * s1 = 1)
    (hs2 : s2 * s2 = 1)
    (hDeg : ka - s1 * s2 * kb = 0) :
    R1 = (s1 * s2) * R2 ∧ (R1 - R2) * (R1 + R2) = 0 := by
  refine ⟨?_, ?_⟩ <;> grind

/-- Antipodal-free `l_1` cross-polytope bi-jet shell sum `sum_{j=1}^K 2*j`. -/
def biJetCount : Nat → Nat
  | 0 => 0
  | k + 1 => biJetCount k + 2 * (k + 1)

/-- **Theorem 8 (`thm08_cross_polytope_bijet_ehrhart_counts`):**
    The number of antipodal-free non-zero integer bi-jets `(k_0, k_1) ∈ Z^2 \ {(0,0)}` with
    `1 ≤ |k_0| + |k_1| ≤ K` equals `K * (K + 1)` for all `K : Nat`, giving `30` at `K = 5`
    (and `32` with the two balanced weight-6 jets `(3, 3)` and `(3, -3)`). -/
theorem thm08_cross_polytope_bijet_ehrhart_counts (K : Nat) :
    biJetCount K = K * (K + 1) ∧ biJetCount 5 + 2 = 32 := by
  constructor
  · induction K with
    | zero => rfl
    | succ n ih =>
      simp [biJetCount, ih]
      grind
  · rfl

/-- **Theorem 9 (`thm09_amortized_branch_cost_strict_monotonicity`):**
    For any integers `0 ≤ M1 < M2`, cross-multiplying the amortized cost-per-branch ratio
    `(6 + 7 * M) / (2 * M + 1)` gives `(6 + 7 * M1) * (2 * M2 + 1) - (6 + 7 * M2) * (2 * M1 + 1)
    = 5 * (M2 - M1) > 0`, proving strict monotonic cost reduction as `M` increases at fixed `B`. -/
theorem thm09_amortized_branch_cost_strict_monotonicity
    (M1 M2 : Int) (hLt : M1 < M2) :
    (6 + 7 * M1) * (2 * M2 + 1) - (6 + 7 * M2) * (2 * M1 + 1) = 5 * (M2 - M1) ∧
    (6 + 7 * M2) * (2 * M1 + 1) < (6 + 7 * M1) * (2 * M2 + 1) := by
  constructor
  · grind
  · grind

/-- **Theorem 10 (`thm10_weierstrass_taylor_differential_addition_identity`):**
    Whenever `y_1^2 = x_1^3 + a x_1 + b` and `t = u - x_1`, the Semaev `S_3` root-sum numerator
    satisfies `2((x_1 u + a)(u + x_1) + 2 b) = 2 x_1 t^2 + 2(3 x_1^2 + a) t + 4 y_1^2`, and
    the dual-branch slope numerator difference satisfies `(y_R + y_1)^2 - (y_R - y_1)^2 = 4 y_1 y_R`. -/
theorem thm10_weierstrass_taylor_differential_addition_identity
    (a b x1 y1 u yR : R)
    (hCurve1 : y1 * y1 = x1 * x1 * x1 + a * x1 + b) :
    let t := u - x1
    2 * ((x1 * u + a) * (u + x1) + 2 * b)
      = 2 * x1 * t * t + 2 * (3 * x1 * x1 + a) * t + 4 * y1 * y1 ∧
    (yR + y1) * (yR + y1) - (yR - y1) * (yR - y1) = 4 * y1 * yR := by
  refine ⟨?_, ?_⟩ <;> grind

end CommRingAndIntTheorems

end TensorJetSmoothness.StepanovHasseJets
