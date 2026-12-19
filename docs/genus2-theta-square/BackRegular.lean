import LowTerms

noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K)
variable {A : Coord K T} {x : T} {t s : T → K}

theorem reg_backA (d : Datum c) (r : Loc A x t) :
    Loc A x (fun y => backA c d (t y)) :=
  ((Affine.const A x 1).add ((Affine.const A x _).mul r)).add
    ((Affine.const A x _).mul (r.pow 2))

theorem reg_adjust (d : Datum c) (r : Loc A x t) (u : Loc A x s)
    (e : backA c d (t x) ≠ 0) :
    PolyLoc A x (fun y => adjustA c d (t y) (s y)) ∧
      PolyLoc A x (fun y => adjustV c d (t y) (s y)) := by
  have co := Affine.const A x
  have a := reg_backA c d r
  have v : Loc A x (fun y => backV c d (t y)) := (co _).add ((co _).mul r)
  have w : Loc A x (fun y => backW c d (t y)) :=
    ((co _).add ((co _).mul r)).add ((co _).mul (r.pow 2))
  have m : Loc A x (fun y => shortSlope c d (t y) (s y)) :=
    (u.add ((r.pow 2).mul v)).neg.div a e
  have b : Loc A x (fun y => squareShift c d (t y) (s y)) :=
    ((w.sub ((co _).mul ((co _).add ((co _).mul r)))).sub (((co 2).mul m).mul v)).div a e
  have fixed := PolyLoc.fixed A x
  have z : PolyLoc A x (fun y => adjust c d (t y) (s y)) :=
    ((b.C.mul (fixed d.a)).add (fixed _)).sub (fixed _)
  exact ⟨((((co 2).mul m).C).mul (fixed d.v)).add (r.C.mul z),
    (((((co 2).mul r).mul b).C.mul (fixed d.v)).add (m.C.mul z)).add
      ((((co (2*c.f.leadingCoeff)).mul r).C.mul (fixed X)).mul (fixed d.v))⟩

variable [CharZero K] [IsAlgClosed K] {F : T → Points c}

theorem back_in_chart (d : Datum c) (r : Loc A x t) (u : Loc A x s)
    (h : ∀ᶠ z in around A x, AtBack c (F z) (t z) (s z)) (e : backA c d (t x) ≠ 0) :
    InChart c A x (fun z => datumClass c d + abel c (F z)) := by
  let g := fun z => readChart c (datumClass c d + abel c (F z))
  have m : ∀ᶠ z in around A x, datumClass c (g z) = datumClass c d + abel c (F z) ∧
      BackStep c d (g z) (t z) (s z) := by
    apply (h.and ((reg_backA c d r).ne e)).mono
    rintro z ⟨f,p⟩
    obtain ⟨b,l,k⟩ := back_translate c f p
    have j : g z = b := by unfold g; rw [← l,read_datum]
    rw [j]
    exact ⟨l,k⟩
  obtain ⟨a,v⟩ := reg_adjust c d r u e
  have ra := reg_pivot c (q := fun z => (g z).a) (p := d.a) r a
    (m.mono fun _ w => w.2.quad)
  have rv := reg_pivot c (q := fun z => (g z).v) (p := d.v) r v
    (m.mono fun _ w => w.2.lin)
  exact ⟨g,reg_from_low c ra.1 ra.2 rv.1 rv.2,m.mono fun _ p => p.1⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.back_in_chart
