/-!
# Module 1: Arithmetic Tensor Geometry & Jordan-Nilradical Catalecticant Smoothness

Zero-dependency Lean 4 (v4.36.0 core) formalization over an arbitrary commutative ring `R`
(`[Lean.Grind.CommRing R]`) of our five foundational tensor-smoothness identities:

1. `thm01_riemann_roch_taylor_norm_cubic_identity`: Exact factorization of the Riemann-Roch
   degree-3 divisor norm polynomial `N_{3, R}(c_1, c_3; x_R + t)` at any curve point `R = (x_R, y_R)`.
2. `thm02_jordan_nilradical_catalecticant_contraction`: Exact rank-1 dyad collapse of the
   `B_B`-contracted Catalecticant matrix `C_B(U)` under arbitrary Stepanov multiplicities `(k_1, k_2)`,
   vanishing of all `2 x 2` minors, and closed-form 1-division rational `1-LP` extraction `C_{1,0} = β C_{0,0}`.
3. `thm03_catalecticant_0lp_nilradical_vanishing`: Identical vanishing of `C_B(U)` on arbitrary
   high-multiplicity `0-LP` divisors (`β ∈ {α_1, α_2}`).
4. `thm04_prony_2lp_catalecticant_kernel_identity`: Exact Prony kernel quadratic identity for
   arbitrary-multiplicity `2-LP` divisors `(q_0, q_1, 1)^T ∈ ker C_B(U)`.
5. `thm05_semaev_s3_symmetric_tensor_expansion`: Symmetric `3 x 3 x 3` tensor decomposition
   and full `S_3` permutation invariance of Semaev's summation polynomial `S_3(u, v, w)`.
-/

namespace TensorJetSmoothness.CatalecticantTensor

section CommRingTheorems

variable {R : Type u} [Lean.Grind.CommRing R]

/-- Short-Weierstrass cubic `f(x) = x^3 + a x + b`. -/
def fCubic (a b x : R) : R :=
  x * x * x + a * x + b

/-- Weighted Newton power sum `p_s = k_1 α_1^s + k_2 α_2^s + β^s` for `s = 0..6`. -/
def powN (x : R) : Nat → R
  | 0 => 1
  | n + 1 => x * powN x n

/-- **Theorem 1 (`thm01_riemann_roch_taylor_norm_cubic_identity`):**
    Whenever `y_R^2 = x_R^3 + a x_R + b`, the norm of `(X - x_R) s_c = t^2 + c_1 t + c_3(Y + y_R)`
    (`t = X - x_R`) factors identically with an exact root at `t = 0` (`X = x_R`) times the monic
    Taylor-shifted cubic `t^3 + (2 c_1 - c_3^2) t^2 + (c_1^2 + 2 y_R c_3 - 3 x_R c_3^2) t
    + (2 y_R c_1 c_3 - (3 x_R^2 + a) c_3^2)`. -/
theorem thm01_riemann_roch_taylor_norm_cubic_identity
    (a b xR yR c1 c3 t : R)
    (hCurve : yR * yR = xR * xR * xR + a * xR + b) :
    let lhs := (t * t + c1 * t + c3 * yR) * (t * t + c1 * t + c3 * yR)
               - c3 * c3 * fCubic a b (xR + t)
    let u2 := 2 * c1 - c3 * c3
    let u1 := c1 * c1 + 2 * yR * c3 - 3 * xR * c3 * c3
    let u0 := 2 * yR * c1 * c3 - (3 * xR * xR + a) * c3 * c3
    lhs = t * (t * t * t + u2 * t * t + u1 * t + u0) := by
  dsimp [fCubic]
  grind

/-- **Theorem 2 (`thm02_jordan_nilradical_catalecticant_contraction`):**
    For any Stepanov multiplicities `k1, k2 ∈ R`, factor-base roots `α1, α2 ∈ R`, and large prime `β ∈ R`,
    contracting the weighted power sums `p_s = k1 α1^s + k2 α2^s + β^s` against the SQUAREFREE radical
    `B_B(X) = (X - α1)(X - α2) = X^2 - (α1 + α2) X + α1 α2` annihilates all `α1, α2` contributions
    regardless of `(k1, k2)`, collapsing `C_{i, j}` to `B_B(β) * β^{i+j}`, forcing all `2 x 2` Hankel
    minors to vanish, and yielding `C_{1,0} = β * C_{0,0}`. -/
theorem thm02_jordan_nilradical_catalecticant_contraction
    (k1 k2 a1 a2 beta : R) :
    let p0 := k1 + k2 + 1
    let p1 := k1 * a1 + k2 * a2 + beta
    let p2 := k1 * a1 * a1 + k2 * a2 * a2 + beta * beta
    let p3 := k1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 + beta * beta * beta
    let p4 := k1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2 + beta * beta * beta * beta
    let p5 := k1 * a1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2 * a2 + beta * beta * beta * beta * beta
    let p6 := k1 * a1 * a1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2 * a2 * a2 + beta * beta * beta * beta * beta * beta
    let b1 := -(a1 + a2)
    let b0 := a1 * a2
    let h0 := p2 + b1 * p1 + b0 * p0
    let h1 := p3 + b1 * p2 + b0 * p1
    let h2 := p4 + b1 * p3 + b0 * p2
    let h3 := p5 + b1 * p4 + b0 * p3
    let h4 := p6 + b1 * p5 + b0 * p4
    let Bbeta := (beta - a1) * (beta - a2)
    h0 = Bbeta ∧
    h1 = Bbeta * beta ∧
    h2 = Bbeta * beta * beta ∧
    h3 = Bbeta * beta * beta * beta ∧
    h4 = Bbeta * beta * beta * beta * beta ∧
    h0 * h2 - h1 * h1 = 0 ∧
    h0 * h3 - h1 * h2 = 0 ∧
    h1 * h3 - h2 * h2 = 0 ∧
    h1 = beta * h0 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> grind

/-- **Theorem 3 (`thm03_catalecticant_0lp_nilradical_vanishing`):**
    For any `0-LP` divisor supported entirely on `{α1, α2}` with arbitrary Stepanov multiplicities
    `k1, k2 ∈ R`, the `3 x 3` radical-contracted Catalecticant Hankel entries `h0..h4` vanish identically. -/
theorem thm03_catalecticant_0lp_nilradical_vanishing
    (k1 k2 a1 a2 : R) :
    let p0 := k1 + k2
    let p1 := k1 * a1 + k2 * a2
    let p2 := k1 * a1 * a1 + k2 * a2 * a2
    let p3 := k1 * a1 * a1 * a1 + k2 * a2 * a2 * a2
    let p4 := k1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2
    let p5 := k1 * a1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2 * a2
    let p6 := k1 * a1 * a1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2 * a2 * a2
    let b1 := -(a1 + a2)
    let b0 := a1 * a2
    (p2 + b1 * p1 + b0 * p0 = 0) ∧
    (p3 + b1 * p2 + b0 * p1 = 0) ∧
    (p4 + b1 * p3 + b0 * p2 = 0) ∧
    (p5 + b1 * p4 + b0 * p3 = 0) ∧
    (p6 + b1 * p5 + b0 * p4 = 0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> grind

/-- **Theorem 4 (`thm04_prony_2lp_catalecticant_kernel_identity`):**
    For any `2-LP` divisor with arbitrary Stepanov multiplicities `(k1, k2)` on `{α1, α2}` and two
    large-prime roots `{β1, β2}`, the Prony vector `(q0, q1, 1) = (β1 β2, -(β1 + β2), 1)` annihilates
    every row of the `3 x 3` radical-contracted Catalecticant matrix `C_B(U)`. -/
theorem thm04_prony_2lp_catalecticant_kernel_identity
    (k1 k2 a1 a2 b1lp b2lp : R) :
    let p0 := k1 + k2 + 2
    let p1 := k1 * a1 + k2 * a2 + b1lp + b2lp
    let p2 := k1 * a1 * a1 + k2 * a2 * a2 + b1lp * b1lp + b2lp * b2lp
    let p3 := k1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 + b1lp * b1lp * b1lp + b2lp * b2lp * b2lp
    let p4 := k1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2 + b1lp * b1lp * b1lp * b1lp + b2lp * b2lp * b2lp * b2lp
    let p5 := k1 * a1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2 * a2 + b1lp * b1lp * b1lp * b1lp * b1lp + b2lp * b2lp * b2lp * b2lp * b2lp
    let p6 := k1 * a1 * a1 * a1 * a1 * a1 * a1 + k2 * a2 * a2 * a2 * a2 * a2 * a2 + b1lp * b1lp * b1lp * b1lp * b1lp * b1lp + b2lp * b2lp * b2lp * b2lp * b2lp * b2lp
    let c1 := -(a1 + a2)
    let c0 := a1 * a2
    let h0 := p2 + c1 * p1 + c0 * p0
    let h1 := p3 + c1 * p2 + c0 * p1
    let h2 := p4 + c1 * p3 + c0 * p2
    let h3 := p5 + c1 * p4 + c0 * p3
    let h4 := p6 + c1 * p5 + c0 * p4
    let q0 := b1lp * b2lp
    let q1 := -(b1lp + b2lp)
    (h0 * q0 + h1 * q1 + h2 = 0) ∧
    (h1 * q0 + h2 * q1 + h3 = 0) ∧
    (h2 * q0 + h3 * q1 + h4 = 0) := by
  refine ⟨?_, ?_, ?_⟩ <;> grind

/-- Semaev summation polynomial `S_3(u, v, w)` in closed symmetric form. -/
def semaevS3 (a b u v w : R) : R :=
  (u * v + u * w + v * w - a) * (u * v + u * w + v * w - a)
  - 4 * (u + v + w) * (u * v * w + b)

/-- **Theorem 5 (`thm05_semaev_s3_symmetric_tensor_expansion`):**
    `S_3(u, v, w)` equals its explicit `3 x 3 x 3` symmetric tensor contraction in basis `(1, x, x^2)`
    and is invariant under the symmetric group `S_3`. -/
theorem thm05_semaev_s3_symmetric_tensor_expansion
    (a b u v w : R) :
    let u2 := u * u
    let v2 := v * v
    let w2 := w * w
    let tensorForm :=
      u2 * v2 + u2 * w2 + v2 * w2
      - 2 * (u2 * v * w + u * v2 * w + u * v * w2)
      - 2 * a * (u * v + u * w + v * w)
      - 4 * b * (u + v + w)
      + a * a
    semaevS3 a b u v w = tensorForm ∧
    semaevS3 a b u v w = semaevS3 a b v u w ∧
    semaevS3 a b u v w = semaevS3 a b w v u := by
  dsimp [semaevS3]
  refine ⟨?_, ?_, ?_⟩ <;> grind

end CommRingTheorems

end TensorJetSmoothness.CatalecticantTensor
