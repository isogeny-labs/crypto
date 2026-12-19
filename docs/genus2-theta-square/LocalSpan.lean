import LocalMap
import Mathlib.Tactic.LinearCombination

/-! Membership in a two-generated ideal of regular functions near a point. -/
noncomputable section
open Filter
namespace ThetaSquare.Affine
variable {K T : Type} [Field K]

def SpanAt (A : Coord K T) (x : T) (e t f : T → K) : Prop :=
  ∃ a b : T → K, Loc A x a ∧ Loc A x b ∧ ∀ᶠ z in around A x, f z = a z*e z + b z*t z

variable {A : Coord K T} {x : T} {e t f g : T → K}

theorem SpanAt.left (A : Coord K T) (x : T) (e t : T → K) : SpanAt A x e t e :=
  ⟨_,_,const A x 1,const A x 0,Eventually.of_forall fun _ => by simp⟩

theorem SpanAt.right (A : Coord K T) (x : T) (e t : T → K) : SpanAt A x e t t :=
  ⟨_,_,const A x 0,const A x 1,Eventually.of_forall fun _ => by simp⟩

theorem SpanAt.zero (A : Coord K T) (x : T) (e t : T → K) :
    SpanAt A x e t (fun _ => 0) :=
  ⟨_,_,const A x 0,const A x 0,Eventually.of_forall fun _ => by simp⟩

theorem SpanAt.add (p : SpanAt A x e t f) (q : SpanAt A x e t g) :
    SpanAt A x e t (fun z => f z + g z) := by
  obtain ⟨a,b,r,s,h⟩ := p
  obtain ⟨u,v,l,k,j⟩ := q
  exact ⟨_,_,r.add l,s.add k,(h.and j).mono fun z d => by dsimp only; rw [d.1,d.2]; ring⟩

theorem SpanAt.sub (p : SpanAt A x e t f) (q : SpanAt A x e t g) :
    SpanAt A x e t (fun z => f z - g z) := by
  obtain ⟨a,b,r,s,h⟩ := p
  obtain ⟨u,v,l,k,j⟩ := q
  exact ⟨_,_,r.sub l,s.sub k,(h.and j).mono fun z d => by dsimp only; rw [d.1,d.2]; ring⟩

theorem SpanAt.scale (p : SpanAt A x e t f) (q : Loc A x g) :
    SpanAt A x e t (fun z => f z*g z) := by
  obtain ⟨a,b,r,s,h⟩ := p
  exact ⟨_,_,r.mul q,s.mul q,h.mono fun z d => by dsimp only; rw [d]; ring⟩

theorem SpanAt.change (p : SpanAt A x e t f) (h : ∀ z, g z = f z) : SpanAt A x e t g :=
  funext h ▸ p

theorem SpanAt.trans {u v : T → K} (h : SpanAt A x e t f)
    (a : SpanAt A x u v e) (b : SpanAt A x u v t) : SpanAt A x u v f := by
  obtain ⟨r,s,p,q,g⟩ := h
  obtain ⟨a,b,k,l,j⟩ := (a.scale p).add (b.scale q)
  exact ⟨_,_,k,l,(g.and j).mono fun z d => d.1.trans (by
    rw [mul_comm (r z),mul_comm (s z)]
    exact d.2)⟩

theorem SpanAt.clear (p : SpanAt A x e t f) :
    ∃ d a b : A, d.val x ≠ 0 ∧ ∀ z, d.val z * f z = a.val z * e z + b.val z * t z := by
  obtain ⟨a,b,⟨u,i,r,j⟩,⟨v,k,s,l⟩,⟨w,h,o,m⟩⟩ := p
  refine ⟨⟨_,A.mul_mem (A.mul_mem i k) h⟩,⟨_,A.mul_mem (A.mul_mem j k) h⟩,
    ⟨_,A.mul_mem (A.mul_mem l i) h⟩,mul_ne_zero (mul_ne_zero r s) o,?_⟩
  intro z
  simp only [Pi.mul_apply]
  by_cases n : w z = 0
  · simp [n]
  · rw [show f z = _ from m z n]
    ring

end ThetaSquare.Affine
