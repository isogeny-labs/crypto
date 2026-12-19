import SurfaceStalk
import DatumPoints

/-! Embedding the affine algebras into a common function field. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}

def embedAt (b : Pic c) : datumRing c →ₐ[K] Mer c where
  toFun a := (inCoords_regular c (b := b) (d := readChart c 0) (global a.property)).rat c
  map_one' := rfl
  map_zero' := rfl
  map_add' _ _ := rfl
  map_mul' _ _ := rfl
  commutes' _ := rfl

theorem JLoc.rep_at (h : JLoc c y f) (k : JLoc c z f) : JRep c z (h.rat c) f := ⟨k,rfl⟩

theorem rep_embed (b : Pic c) (d : Datum c) (a : datumRing c) :
    JRep c (chart c b d) (embedAt c b a) (inCoords c b a.val) :=
  JLoc.rep_at c (inCoords_regular c (b := b) (d := readChart c 0) (global a.property))
    (inCoords_regular c (b := b) (d := d) (global a.property))

@[simp] theorem eval_embed (b : Pic c) (d : Datum c) (a : datumRing c) :
    jval c (chart c b d) (embedAt c b a) = a.val d :=
  ((rep_embed c b d a).value c).trans (inCoords_chart c b _ _)

@[simp] theorem unit_embed (b : Pic c) (d : Datum c) (a : datumRing c) :
    JUnit c (chart c b d) (embedAt c b a) ↔ a.val d ≠ 0 := by
  rw [(rep_embed c b d a).unit_iff c,inCoords_chart]

theorem embed_injective (b : Pic c) : Function.Injective (embedAt c b) := by
  intro a p e
  apply Subtype.ext
  funext d
  rw [← eval_embed c b d a,e,eval_embed]

instance datum_domain : IsDomain (datumRing c) :=
  (embed_injective c 0).isDomain _

theorem JRep.local_eq (h : JRep c z r f) (k : JRep c z s g)
    (e : ∀ᶠ y in 𝓝 z, f y = g y) : r = s :=
  (h.iff_eq c k).mpr (e.filter_mono (gen_le c z))

theorem chart_denominator {b : Pic c} {d : Datum c} (h : JGood c (chart c b d) r) :
    ∃ a p : datumRing c, a.val d ≠ 0 ∧ embedAt c b a * r = embedAt c b p := by
  obtain ⟨f,u⟩ := h
  obtain ⟨a,ha,n,v⟩ := u.regular b d rfl
  refine ⟨⟨a,ha⟩,⟨_,v⟩,n,?_⟩
  apply ((rep_embed c b d _).mul c u).local_eq c (rep_embed c b d _)
  rw [chart_near]
  exact Eventually.of_forall fun t => by simp only [inCoords_chart,Pi.mul_apply]

theorem chart_good {b : Pic c} {d : Datum c} {a p : datumRing c}
    (n : a.val d ≠ 0) (e : embedAt c b a * r = embedAt c b p) : JGood c (chart c b d) r := by
  have u := (unit_embed c b d a).mpr n
  have g := (rep_embed c b d p).good c
  rw [← e] at g
  simpa only [inv_mul_cancel_left₀ u.1] using u.2.2.mul c g

theorem chart_fraction (b : Pic c) (r : Mer c) :
    ∃ a p : datumRing c, a ≠ 0 ∧ embedAt c b a * r = embedAt c b p := by
  obtain ⟨z,u,g⟩ := ((gen_out c b).and (gen_good c r)).exists
  rw [← chart_read c u] at g
  obtain ⟨a,p,n,e⟩ := chart_denominator c g
  exact ⟨a,p,fun t => n (by rw [t]; rfl),e⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.chart_fraction
