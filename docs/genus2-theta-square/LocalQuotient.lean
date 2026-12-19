import Mathlib.Order.Filter.Basic
import Mathlib.Algebra.Algebra.Pi
import Mathlib.RingTheory.Adjoin.Basic
import Mathlib.Topology.Basic
import Mathlib.Tactic.Ring

/-! Zariski neighborhoods and regular functions on classical affine charts.
The denominator in Loc clears the function everywhere, since one may
multiply numerator and denominator by a further local denominator. -/
noncomputable section
open Filter
namespace ThetaSquare.Affine
variable {K X Y Z : Type} [Field K]

abbrev Coord (K X : Type) [Field K] := Subalgebra K (X → K)

def around (A : Coord K X) (x : X) : Filter X where
  sets := {s | ∃ b ∈ A, b x ≠ 0 ∧ ∀ y, b y ≠ 0 → y ∈ s}
  univ_sets := ⟨1,A.one_mem,one_ne_zero,fun _ _ => True.intro⟩
  sets_of_superset := by
    rintro s t ⟨b,hb,hx,h⟩ st
    exact ⟨b,hb,hx,fun y hy => st (h y hy)⟩
  inter_sets := by
    rintro s t ⟨b,hb,hx,h⟩ ⟨a,ha,hy,g⟩
    exact ⟨b*a,A.mul_mem hb ha,mul_ne_zero hx hy,fun y he =>
      ⟨h y (left_ne_zero_of_mul he),g y (right_ne_zero_of_mul he)⟩⟩

variable {A : Coord K X} {x : X} {f g : X → K}

theorem center {p : X → Prop} (h : ∀ᶠ y in around A x, p y) : p x := by
  obtain ⟨b,_,e,h⟩ := h
  exact h _ e

theorem basic (h : f ∈ A) (ne : f x ≠ 0) : ∀ᶠ y in around A x, f y ≠ 0 :=
  ⟨f,h,ne,fun _ a => a⟩

theorem localize {p : X → Prop} (h : ∀ᶠ y in around A x, p y) :
    ∀ᶠ z in around A x, ∀ᶠ y in around A z, p y := by
  obtain ⟨b,hb,e,h⟩ := h
  exact ⟨b,hb,e,fun _ hy => ⟨b,hb,hy,h⟩⟩

def Loc (A : Coord K X) (x : X) (f : X → K) : Prop :=
  ∃ b ∈ A, b x ≠ 0 ∧ b * f ∈ A

theorem global (h : f ∈ A) : Loc A x f := ⟨1,A.one_mem,one_ne_zero,by rwa [one_mul]⟩

theorem const (A : Coord K X) (x : X) (k : K) : Loc A x (fun _ => k) :=
  global (A.algebraMap_mem k)

theorem Loc.add (hf : Loc A x f) (hg : Loc A x g) : Loc A x (fun y => f y + g y) := by
  obtain ⟨a,ha,e,u⟩ := hf
  obtain ⟨b,hb,r,v⟩ := hg
  refine ⟨a*b,A.mul_mem ha hb,mul_ne_zero e r,?_⟩
  change _ * (f + g) ∈ A
  rw [mul_add,mul_right_comm,mul_assoc a b g]
  exact A.add_mem (A.mul_mem u hb) (A.mul_mem ha v)

theorem Loc.mul (hf : Loc A x f) (hg : Loc A x g) : Loc A x (fun y => f y * g y) := by
  obtain ⟨a,ha,e,u⟩ := hf
  obtain ⟨b,hb,r,v⟩ := hg
  refine ⟨a*b,A.mul_mem ha hb,mul_ne_zero e r,?_⟩
  change _ * (f * g) ∈ A
  rw [mul_mul_mul_comm]
  exact A.mul_mem u v

theorem Loc.neg (hf : Loc A x f) : Loc A x (fun y => -f y) := by
  obtain ⟨a,ha,e,u⟩ := hf
  exact ⟨a,ha,e,by change a * (-f) ∈ A; rw [mul_neg]; exact A.neg_mem u⟩

theorem Loc.sub (hf : Loc A x f) (hg : Loc A x g) : Loc A x (fun y => f y - g y) :=
  by simpa only [sub_eq_add_neg] using hf.add hg.neg

theorem Loc.pow (hf : Loc A x f) (n : ℕ) : Loc A x (fun y => f y ^ n) := by
  induction n with
  | zero => simpa using const A x 1
  | succ n ih => simp only [pow_succ]; exact ih.mul hf

theorem Loc.inv (hf : Loc A x f) (h : f x ≠ 0) : Loc A x (fun y => (f y)⁻¹) := by
  obtain ⟨a,ha,e,u⟩ := hf
  refine ⟨(a*f)*f*a,?_,mul_ne_zero (mul_ne_zero (mul_ne_zero e h) h) e,?_⟩
  · rw [mul_assoc (a*f),mul_comm f a]
    exact A.mul_mem u u
  have eq : (a*f)*f*a*(fun y => (f y)⁻¹) = (a*f)*a := by
    funext y
    simp only [Pi.mul_apply]
    by_cases ne : f y = 0
    · simp [ne]
    rw [mul_right_comm _ (a y),mul_assoc (a y * f y),mul_inv_cancel₀ ne,mul_one]
  rw [eq]
  exact A.mul_mem u ha

theorem Loc.div (hf : Loc A x f) (hg : Loc A x g) (h : g x ≠ 0) :
    Loc A x (fun y => f y / g y) := by
  simp only [div_eq_mul_inv]
  exact hf.mul (hg.inv h)

theorem Loc.ne (hf : Loc A x f) (h : f x ≠ 0) : ∀ᶠ y in around A x, f y ≠ 0 := by
  obtain ⟨a,_,e,u⟩ := hf
  exact (basic u (show (a*f) x ≠ 0 from mul_ne_zero e h)).mono fun _ t => right_ne_zero_of_mul t

theorem Loc.near (hf : Loc A x f) : ∀ᶠ y in around A x, Loc A y f := by
  obtain ⟨a,ha,e,u⟩ := hf
  exact (basic ha e).mono fun _ h => ⟨a,ha,h,u⟩

theorem Loc.change (hf : Loc A x f) (e : ∀ᶠ y in around A x, f y = g y) : Loc A x g := by
  obtain ⟨a,ha,r,u⟩ := hf
  obtain ⟨b,hb,s,v⟩ := e
  refine ⟨b*a,A.mul_mem hb ha,mul_ne_zero s r,?_⟩
  have h : b*a*g = b*(a*f) := by
    funext y
    by_cases ne : b y = 0
    · simp [ne]
    simp [show f y = g y from v y ne,mul_assoc]
  rw [h]
  exact A.mul_mem hb u

end ThetaSquare.Affine
