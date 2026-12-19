import Mathlib.Order.Filter.Finite
import LocalQuotient
import Mathlib.Topology.Order

/-! Regular maps of affine algebraic sets and the induced point topology. -/
noncomputable section
open Filter Topology
namespace ThetaSquare.Affine
variable {K X Y Z ι : Type} [Field K]

@[instance_reducible] def zariski (A : Coord K X) := TopologicalSpace.mkOfNhds (around A)

theorem zariski_nhds (A : Coord K X) (x : X) :
    @nhds X (zariski A) x = around A x :=
  TopologicalSpace.nhds_mkOfNhds _ _ (fun _ s h => center (p := (· ∈ s)) h)
    (fun _ s h => localize (p := (· ∈ s)) h)

def RegularAt (A : Coord K X) (B : Coord K Y) (t : X → Y) (x : X) : Prop :=
  ∀ h ∈ B, Loc A x (fun y => h (t y))

variable {A : Coord K X} {B : Coord K Y} {C : Coord K Z} {t : X → Y} {u : Y → Z} {x : X}

theorem RegularAt.tendsto (h : RegularAt A B t x) :
    Tendsto t (around A x) (around B (t x)) := by
  rw [tendsto_def]
  rintro _ ⟨p,hp,r,k⟩
  exact ((h _ hp).ne r).mono fun y j => k _ j

theorem Loc.comp (ht : RegularAt A B t x) {f : Y → K} (h : Loc B (t x) f) :
    Loc A x (fun y => f (t y)) := by
  obtain ⟨b,hb,e,g⟩ := h
  apply ((ht _ g).div (ht _ hb) e).change
  exact ((ht _ hb).ne e).mono fun y hy => mul_div_cancel_left₀ (f (t y)) hy

theorem RegularAt.comp (hu : RegularAt B C u (t x)) (ht : RegularAt A B t x) :
    RegularAt A C (fun y => u (t y)) x :=
  fun _ h => Loc.comp ht (hu _ h)

theorem RegularAt.change {v : X → Y} (ht : RegularAt A B t x)
    (e : ∀ᶠ y in around A x, t y = v y) : RegularAt A B v x :=
  fun p hp => (ht _ hp).change (e.mono fun _ h => congrArg p h)

theorem regular_id (A : Coord K X) (x : X) : RegularAt A A id x :=
  fun _ h => global h

theorem regular_const (A : Coord K X) (B : Coord K Y) (y : Y) (x : X) :
    RegularAt A B (fun _ => y) x := fun _ _ => const A x _

def generated (v : ι → X → K) : Coord K X := Algebra.adjoin K (Set.range v)

theorem coord_mem (v : ι → X → K) (i : ι) : v i ∈ generated v :=
  Algebra.subset_adjoin ⟨i,rfl⟩

theorem regular_iff (v : ι → Y → K) :
    RegularAt A (generated v) t x ↔ ∀ i, Loc A x (fun y => v i (t y)) := by
  refine ⟨fun h i => h _ (coord_mem v i),?_⟩
  intro w p hp
  induction hp using Algebra.adjoin_induction with
  | mem a h =>
    obtain ⟨i,rfl⟩ := h
    exact w i
  | algebraMap r => exact const _ _ r
  | add _ _ _ _ h k => exact h.add k
  | mul _ _ _ _ h k => exact h.mul k

theorem regular_near [Finite ι] (v : ι → Y → K) (h : RegularAt A (generated v) t x) :
    ∀ᶠ y in around A x, RegularAt A (generated v) t y := by
  simp only [regular_iff,Filter.eventually_all] at *
  exact fun i => (h i).near

end ThetaSquare.Affine
