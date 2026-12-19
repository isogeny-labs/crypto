import Mathlib.Tactic.LinearCombination
import LocalMap

/-! Regularity descends along a quadratic cover on its distinct-root locus. -/
noncomputable section
open Filter
namespace ThetaSquare.Affine
variable {K X Y : Type} [Field K]

def TwoRoots (π : Y → X) (r : Y → K) (x : X) : Prop :=
  ∃ p q, π p = x ∧ π q = x ∧ r p ≠ r q

def RelativeLinear (A : Coord K X) (π : Y → X) (r : Y → K) (x : X) (f : Y → K) : Prop :=
  ∃ a b : X → K, Loc A x a ∧ Loc A x b ∧
    ∀ y, f y = a (π y) + r y * b (π y)

structure SplitAt (A : Coord K X) (B : Coord K Y) (π : Y → X) (r : Y → K) (x : X) : Prop where
  two : ∀ᶠ z in around A x, TwoRoots π r z
  linear : ∀ f ∈ B, RelativeLinear A π r x f

variable {A : Coord K X} {B : Coord K Y} {π : Y → X} {r : Y → K} {x : X} {y : Y}

theorem TwoRoots.compare (t : TwoRoots π r x) (a b u v : K)
    (h : ∀ z, π z = x → a + r z*b = u + r z*v) : a = u ∧ b = v := by
  obtain ⟨p,q,hp,hq,ne⟩ := t
  have e : b = v := by
    apply mul_left_cancel₀ (sub_ne_zero.mpr ne)
    linear_combination h p hp - h q hq
  exact ⟨add_right_cancel (show a + r p*v = u + r p*v by simpa only [e] using h p hp),e⟩

theorem SplitAt.near (s : SplitAt A B π r (π y)) {p : X → Prop}
    (h : ∀ᶠ z in around B y, p (π z)) : ∀ᶠ w in around A (π y), p w := by
  obtain ⟨f,hf,e,h⟩ := h
  obtain ⟨a,b,l,k,m⟩ := s.linear f hf
  have g : ∀ᶠ w in around A (π y), a w ≠ 0 ∨ b w ≠ 0 := by
    by_cases w : a (π y) = 0
    · rw [m,w,zero_add] at e
      exact (k.ne (right_ne_zero_of_mul e)).mono fun _ t => Or.inr t
    · exact (l.ne w).mono fun _ t => Or.inl t
  refine (s.two.and g).mono ?_
  rintro w ⟨t,ne⟩
  by_contra hn
  have z := t.compare (a w) (b w) 0 0 (by
    intro u hu
    have eq : f u = 0 := by
      by_contra he
      exact hn (hu ▸ (show p (π u) from h u he))
    rw [m,hu] at eq
    simpa using eq)
  exact ne.elim (· z.1) (· z.2)

theorem SplitAt.descend (s : SplitAt A B π r (π y)) {f : X → K}
    (h : Loc B y (fun u => f (π u))) : Loc A (π y) f := by
  obtain ⟨g,hg,ne,m⟩ := h
  obtain ⟨a,b,la,lb,e⟩ := s.linear g hg
  obtain ⟨u,v,lu,lv,j⟩ := s.linear _ m
  have eq : ∀ᶠ w in around A (π y), u w = a w * f w ∧ v w = b w * f w := by
    apply s.two.mono
    intro w t
    apply t.compare
    intro z hz
    have k := j z
    simp only [Pi.mul_apply,e,hz] at k
    rw [← k,add_mul,mul_assoc]
  by_cases ha : a (π y) = 0
  · rw [e,ha,zero_add] at ne
    have z := right_ne_zero_of_mul ne
    exact (lv.div lb z).change ((eq.and (lb.ne z)).mono fun w h => by
      rw [h.1.2,mul_div_cancel_left₀ _ h.2])
  · exact (lu.div la ha).change ((eq.and (la.ne ha)).mono fun w h => by
      rw [h.1.1,mul_div_cancel_left₀ _ h.2])

end ThetaSquare.Affine
