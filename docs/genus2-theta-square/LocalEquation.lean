import SurfaceLocal

/-! Passage from affine generators to the reduced local ideal. -/
noncomputable section
open Filter Topology
namespace ThetaSquare.Affine
variable {K T : Type} [Field K] {A : Coord K T} {S : Set T} {x : T} {e f : T → K}

theorem Cuts.near (h : Cuts A S x e) : ∀ᶠ y in around A x, Cuts A S y e := by
  obtain ⟨d,hd,n,t⟩ := h.principal
  exact (basic hd n).mono fun _ a => ⟨h.polynomial,h.zero,d,hd,a,t⟩

theorem Cuts.divide (h : Cuts A S x e) (r : Loc A x f)
    (v : ∀ᶠ y in around A x, y ∈ S → f y = 0) :
    ∃ a, Loc A x a ∧ ∀ᶠ y in around A x, f y = e y * a y := by
  obtain ⟨b,hb,bx,p⟩ := r
  obtain ⟨u,hu,ux,w⟩ := v
  obtain ⟨d,hd,dx,g⟩ := h.principal
  obtain ⟨a,ha,j⟩ := g _ (A.mul_mem hu p) (by
    intro y hy
    by_cases t : u y = 0
    · simp [t]
    simp [show f y = 0 from w y t hy])
  have m := A.mul_mem hd (A.mul_mem hu hb)
  have n : (d*(u*b)) x ≠ 0 := mul_ne_zero dx (mul_ne_zero ux bx)
  refine ⟨_,(global ha).div (global m) n,(basic m n).mono ?_⟩
  intro y t
  rw [← mul_div_assoc,eq_div_iff t,← j]
  simp only [Pi.mul_apply]
  ring

end ThetaSquare.Affine

open ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

structure LocalEq (S : Set (Pic c)) (z : Pic c) (e : Pic c → K) : Prop where
  regular : JLoc c z e
  zero : ∀ᶠ y in 𝓝 z, y ∈ S → e y = 0
  divide : ∀ f, JLoc c z f → (∀ᶠ y in 𝓝 z, y ∈ S → f y = 0) →
    ∃ a, JLoc c z a ∧ ∀ᶠ y in 𝓝 z, f y = e y * a y

def inCoords (b : Pic c) (e : Datum c → K) (z : Pic c) : K :=
  e (readChart c (z+b))

@[simp] theorem inCoords_chart (b : Pic c) (e : Datum c → K) (d : Datum c) :
    inCoords c b e (chart c b d) = e d := by rw [inCoords,read_chart]

theorem inCoords_regular {b : Pic c} {d : Datum c} {e : Datum c → K}
    (h : Loc (datumRing c) d e) : JLoc c (chart c b d) (inCoords c b e) := by
  apply local_chart
  simpa only [inCoords_chart] using h

theorem cuts_equation {S : Set (Pic c)} {b : Pic c} {d : Datum c} {e : Datum c → K}
    (h : Cuts (datumRing c) (chart c b ⁻¹' S) d e) :
    LocalEq c S (chart c b d) (inCoords c b e) := by
  refine ⟨inCoords_regular c (global h.polynomial),?_,?_⟩
  · rw [chart_near]
    exact Eventually.of_forall fun u a => (inCoords_chart c b e u).trans (h.zero u a)
  intro f hf v
  rw [chart_near] at v
  obtain ⟨a,ha,g⟩ := h.divide (hf b d rfl) v
  refine ⟨_,inCoords_regular c ha,?_⟩
  rw [chart_near]
  simpa only [inCoords_chart] using g

theorem theta_eqn (z : Pic c) :
    ∃ e, ∀ᶠ y in 𝓝 z, LocalEq c (thetaSet c) y e := by
  by_cases v : z ∈ thetaSet c
  · obtain ⟨b,d,rfl,e,h⟩ := theta_principal c v
    refine ⟨inCoords c b e,?_⟩
    rw [chart_near]
    exact h.near.mono fun _ j => cuts_equation c j
  refine ⟨fun _ => 1,?_⟩
  have w : ∀ᶠ y in 𝓝 z, y ∉ thetaSet c := (theta_closed c).isOpen_compl.mem_nhds v
  exact (eventually_eventually_nhds.mpr w).mono fun y a =>
    ⟨jConst c y 1,a.mono fun _ g t => (g t).elim,
      fun f hf _ => ⟨f,hf,Eventually.of_forall fun u => (one_mul (f u)).symm⟩⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.theta_eqn
