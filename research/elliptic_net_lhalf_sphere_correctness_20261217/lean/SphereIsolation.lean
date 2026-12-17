import Std

/-!
Semantic core of the sphere-isolation step in Sections 3--4 of Zhang's
elliptic-net ECDLP preprint.  The curve-specific gate theorem is deliberately
an input: this file proves what finite sphere summation and digit restriction
do once that support equivalence is available.
-/

namespace EllipticNetSphere

variable {ι R δ κ : Type}

def sumWeights (zero : R) (add : R → R → R) (w : ι → R) : List ι → R
  | [] => zero
  | x :: xs => add (w x) (sumWeights zero add w xs)

theorem sumWeights_zero (zero : R) (add : R → R → R)
    (hzeroLeft : ∀ a, add zero a = a) (w : ι → R) (xs : List ι)
    (hzero : ∀ x ∈ xs, w x = zero) : sumWeights zero add w xs = zero := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      have hx : w x = zero := hzero x (by simp)
      have htail : ∀ y ∈ xs, w y = zero := by
        intro y hy
        exact hzero y (by simp [hy])
      rw [sumWeights, hx, ih htail, hzeroLeft]

theorem sumWeights_eq_unique [DecidableEq ι]
    (zero : R) (add : R → R → R)
    (hzeroLeft : ∀ a, add zero a = a) (hzeroRight : ∀ a, add a zero = a)
    (w : ι → R) (xs : List ι) (q : ι)
    (hnodup : xs.Nodup) (hq : q ∈ xs)
    (hzero : ∀ x ∈ xs, x ≠ q → w x = zero) :
    sumWeights zero add w xs = w q := by
  induction xs with
  | nil => simp at hq
  | cons x xs ih =>
      have htailNodup : xs.Nodup := by
        exact (List.nodup_cons.mp hnodup).2
      by_cases hxq : x = q
      · subst x
        have hqnot : q ∉ xs := by
          exact (List.nodup_cons.mp hnodup).1
        have htailZero : ∀ y ∈ xs, w y = zero := by
          intro y hy
          exact hzero y (by simp [hy]) (by
            intro hyq
            subst y
            exact hqnot hy)
        rw [sumWeights, sumWeights_zero zero add hzeroLeft w xs htailZero, hzeroRight]
      · have hqTail : q ∈ xs := by
          rcases List.mem_cons.mp hq with hEq | hTail
          · exact False.elim (hxq hEq.symm)
          · exact hTail
        have hxZero : w x = zero := hzero x (by simp) hxq
        have hzeroTail : ∀ y ∈ xs, y ≠ q → w y = zero := by
          intro y hy hyq
          exact hzero y (by simp [hy]) hyq
        rw [sumWeights, hxZero, ih htailNodup hqTail hzeroTail, hzeroLeft]

theorem sphere_isolation [DecidableEq ι]
    (zero : R) (add : R → R → R)
    (hzeroLeft : ∀ a, add zero a = a) (hzeroRight : ∀ a, add a zero = a)
    (sphere : List ι) (weight : ι → R) (q : ι)
    (hnodup : sphere.Nodup) (hq : q ∈ sphere)
    (hsupport : ∀ x ∈ sphere, x ≠ q → weight x = zero) :
    sumWeights zero add weight sphere = weight q :=
  sumWeights_eq_unique zero add hzeroLeft hzeroRight weight sphere q hnodup hq hsupport

theorem empty_sphere (zero : R) (add : R → R → R)
    (hzeroLeft : ∀ a, add zero a = a)
    (sphere : List ι) (weight : ι → R)
    (hsupport : ∀ x ∈ sphere, weight x = zero) :
    sumWeights zero add weight sphere = zero :=
  sumWeights_zero zero add hzeroLeft weight sphere hsupport

def firstNonzero [DecidableEq R]
    (zero : R) (score : δ → R) : List δ → Option δ
  | [] => none
  | d :: ds => if score d = zero then firstNonzero zero score ds else some d

theorem firstNonzero_eq_unique [DecidableEq R] [DecidableEq δ]
    (zero : R) (score : δ → R) (digits : List δ) (dstar : δ)
    (hmem : dstar ∈ digits) (hstar : score dstar ≠ zero)
    (hzero : ∀ d ∈ digits, d ≠ dstar → score d = zero) :
    firstNonzero zero score digits = some dstar := by
  induction digits with
  | nil => simp at hmem
  | cons d ds ih =>
      by_cases hd : d = dstar
      · subst d
        simp [firstNonzero, hstar]
      · have hdZero : score d = zero := hzero d (by simp) hd
        have hmemTail : dstar ∈ ds := by
          rcases List.mem_cons.mp hmem with hEq | hTail
          · exact False.elim (hd hEq.symm)
          · exact hTail
        have hzeroTail : ∀ e ∈ ds, e ≠ dstar → score e = zero := by
          intro e he hne
          exact hzero e (by simp [he]) hne
        simp [firstNonzero, hdZero, ih hmemTail hzeroTail]

def recoverPath [DecidableEq R]
    (zero : R) (candidates : κ → List δ) (score : κ → δ → R) :
    List κ → Option (List δ)
  | [] => some []
  | level :: levels =>
      match firstNonzero zero (score level) (candidates level),
            recoverPath zero candidates score levels with
      | some d, some ds => some (d :: ds)
      | _, _ => none

theorem recoverPath_eq [DecidableEq R]
    (zero : R) (candidates : κ → List δ) (score : κ → δ → R)
    (digit : κ → δ) (levels : List κ)
    (hchoose : ∀ level ∈ levels,
      firstNonzero zero (score level) (candidates level) = some (digit level)) :
    recoverPath zero candidates score levels = some (levels.map digit) := by
  induction levels with
  | nil => rfl
  | cons level levels ih =>
      have hhead := hchoose level (by simp)
      have htail : ∀ k ∈ levels,
          firstNonzero zero (score k) (candidates k) = some (digit k) := by
        intro k hk
        exact hchoose k (by simp [hk])
      simp [recoverPath, hhead, ih htail]

#print axioms sphere_isolation
#print axioms empty_sphere
#print axioms firstNonzero_eq_unique
#print axioms recoverPath_eq

end EllipticNetSphere

