import OriginTheta

/-! Local regular functions on the translated quadratic atlas. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

def JLoc (z : Pic c) (f : Pic c → K) : Prop :=
  ∀ b d, chart c b d = z → Loc (datumRing c) d (fun u => f (chart c b u))

variable {z : Pic c} {f g : Pic c → K}

theorem all_charts (z : Pic c) : ∃ b d, chart c b d = z := by
  obtain ⟨b,h⟩ := choose_chart c z
  exact ⟨b,_,chart_read c h⟩

theorem read_chart (b : Pic c) (d : Datum c) : readChart c (chart c b d + b) = d := by
  rw [chart,sub_add_cancel,read_datum]

theorem chart_near (b : Pic c) (d : Datum c) (p : Pic c → Prop) :
    (∀ᶠ y in 𝓝 (chart c b d), p y) ↔ ∀ᶠ u in around (datumRing c) d, p (chart c b u) := by
  rw [jac_nhds,jacNear_chart,eventually_map]

theorem from_chart {A : Coord K T} {x : T} {F : T → Pic c} (r : RegularJ c A x F)
    (b : Pic c) {d : Datum c} (e : chart c b d = F x)
    (h : Loc (datumRing c) d (fun u => f (chart c b u))) : Loc A x (fun y => f (F y)) := by
  have j := r.chart c b (by rw [← e]; exact chart_out c b d)
  have g := (datum_regular c).mpr (j.reg c)
  have eq : readChart c (F x + b) = d := by rw [← e,read_chart]
  have a := Loc.comp g (f := fun u => f (chart c b u)) (by rwa [eq])
  exact a.change ((j.near c).mono fun y t => congrArg f (chart_read c (t.out c)))

theorem JLoc.comp {A : Coord K T} {x : T} {F : T → Pic c} (h : JLoc c (F x) f)
    (r : RegularJ c A x F) : Loc A x (fun y => f (F y)) := by
  obtain ⟨b,d,e⟩ := all_charts c (F x)
  exact from_chart c r b e (h b d e)

theorem local_chart {b : Pic c} {d : Datum c}
    (h : Loc (datumRing c) d (fun u => f (chart c b u))) : JLoc c (chart c b d) f :=
  fun a v e => from_chart c (chart_regular c a v) b e.symm h

theorem JLoc.near (h : JLoc c z f) : ∀ᶠ y in 𝓝 z, JLoc c y f := by
  obtain ⟨b,d,rfl⟩ := all_charts c z
  rw [chart_near]
  exact (h b d rfl).near.mono fun _ k => local_chart c k

theorem JLoc.change (h : JLoc c z f) (e : ∀ᶠ y in 𝓝 z, f y = g y) : JLoc c z g := by
  intro b d w
  apply (h b d w).change
  rw [← w,chart_near] at e
  exact e

theorem JLoc.ne (h : JLoc c z f) (e : f z ≠ 0) : ∀ᶠ y in 𝓝 z, f y ≠ 0 := by
  obtain ⟨b,d,rfl⟩ := all_charts c z
  rw [chart_near]
  exact (h b d rfl).ne e

theorem jConst (z : Pic c) (a : K) : JLoc c z (fun _ => a) :=
  fun _ _ _ => Affine.const _ _ _

theorem JLoc.add (h : JLoc c z f) (k : JLoc c z g) : JLoc c z (fun u => f u + g u) :=
  fun _ _ e => (h _ _ e).add (k _ _ e)

theorem JLoc.sub (h : JLoc c z f) (k : JLoc c z g) : JLoc c z (fun u => f u - g u) :=
  fun _ _ e => (h _ _ e).sub (k _ _ e)

theorem JLoc.neg (h : JLoc c z f) : JLoc c z (fun u => -f u) :=
  fun _ _ e => (h _ _ e).neg

theorem JLoc.mul (h : JLoc c z f) (k : JLoc c z g) : JLoc c z (fun u => f u * g u) :=
  fun _ _ e => (h _ _ e).mul (k _ _ e)

theorem JLoc.pow (h : JLoc c z f) (n : ℕ) : JLoc c z (fun u => f u ^ n) :=
  fun _ _ e => (h _ _ e).pow n

theorem JLoc.inv (h : JLoc c z f) (n : f z ≠ 0) : JLoc c z (fun u => (f u)⁻¹) :=
  fun _ _ e => (h _ _ e).inv (by rwa [e])

theorem JLoc.div (h : JLoc c z f) (k : JLoc c z g) (n : g z ≠ 0) :
    JLoc c z (fun u => f u / g u) :=
  fun _ _ e => (h _ _ e).div (k _ _ e) (by rwa [e])

theorem JLoc.translate (a : Pic c) (h : JLoc c (z+a) f) : JLoc c z (fun u => f (u+a)) := by
  rintro b d rfl
  exact h.comp c (F := fun u => chart c b u + a) ((chart_regular c b d).translate c a)

theorem JLoc.inversion (h : JLoc c (-z) f) : JLoc c z (fun u => f (-u)) := by
  rintro b d rfl
  exact h.comp c (F := fun u => -chart c b u) ((chart_regular c b d).neg c)

end ThetaSquare.Quintic
