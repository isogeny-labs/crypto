import PlaneIdeal

/-! A local function is expanded in two parameters if its difference
from its value at the center belongs to their ideal. -/
noncomputable section
open Filter
namespace ThetaSquare.Affine
variable {K T : Type} [Field K] {A : Coord K T} {x : T}
  {e t f g : T → K}

structure Expansion (A : Coord K T) (x : T) (e t f : T → K) : Prop where
  regular : Loc A x f
  diff : SpanAt A x e t (fun y => f y - f x)

theorem Expansion.fixed (A : Coord K T) (x : T) (e t : T → K) (a : K) :
    Expansion A x e t (fun _ => a) :=
  ⟨const _ _ _,(SpanAt.zero _ _ _ _).change (fun _ => sub_self a)⟩

theorem Expansion.add (h : Expansion A x e t f) (k : Expansion A x e t g) :
    Expansion A x e t (fun z => f z + g z) :=
  ⟨h.regular.add k.regular,(h.diff.add k.diff).change (fun _ => by ring)⟩

theorem Expansion.sub (h : Expansion A x e t f) (k : Expansion A x e t g) :
    Expansion A x e t (fun z => f z - g z) :=
  ⟨h.regular.sub k.regular,(h.diff.sub k.diff).change (fun _ => by ring)⟩

theorem Expansion.mul (h : Expansion A x e t f) (k : Expansion A x e t g) :
    Expansion A x e t (fun z => f z * g z) :=
  ⟨h.regular.mul k.regular,
    ((h.diff.scale k.regular).add (k.diff.scale (const A x (f x)))).change
      (fun _ => by ring)⟩

theorem Expansion.scale (h : Expansion A x e t f) (b : K) :
    Expansion A x e t (fun y => f y * b) := h.mul (fixed _ _ _ _ _)

theorem Expansion.change (p : Expansion A x e t f) (h : ∀ z, g z = f z) :
    Expansion A x e t g :=
  funext h ▸ p

theorem SpanAt.cancel (g : T → K) (hg : Loc A x g) (ne : g x ≠ 0)
    (p : SpanAt A x e t (fun y => f y * g y)) : SpanAt A x e t f := by
  obtain ⟨a,b,i,j,h⟩ := p
  refine ⟨_,_,i.div hg ne,j.div hg ne,?_⟩
  refine (h.and (hg.ne ne)).mono ?_
  rintro y ⟨eq,q⟩
  rw [div_mul_eq_mul_div,div_mul_eq_mul_div,← add_div,← eq,mul_div_cancel_right₀ _ q]

theorem generators_parameters {ι : Type} (v : ι → T → K)
    (h : ∀ i, Expansion (generated v) x e t (v i)) :
    Parameters (generated v) x e t := by
  intro p hp
  have u : Expansion (generated v) x e t p := by
    induction hp using Algebra.adjoin_induction with
    | mem _ g => obtain ⟨i,rfl⟩ := g; exact h i
    | algebraMap a => exact Expansion.fixed _ _ _ _ a
    | add _ _ _ _ i j => exact i.add j
    | mul _ _ _ _ i j => exact i.mul j
  exact u.diff

end ThetaSquare.Affine
