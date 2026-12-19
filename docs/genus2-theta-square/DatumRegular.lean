import LocalPolynomial
import AffineDatum

noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K)

def datumRing : Coord K (Datum c) := generated (fun i d => encode c d i)
def finiteRing : Coord K (Aff c) := generated (fun i p => (![p.val.1,p.val.2] : Fin 2 → K) i)

variable {A : Coord K T} {x : T} {d : T → Datum c} {p : T → Aff c}

structure RegDatum (A : Coord K T) (x : T) (d : T → Datum c) : Prop where
  a : PolyLoc A x (fun y => (d y).a)
  v : PolyLoc A x (fun y => (d y).v)
  w : PolyLoc A x (fun y => (d y).w c)

structure RegFinite (A : Coord K T) (x : T) (p : T → Aff c) : Prop where
  fst : Loc A x (fun y => (p y).val.1)
  snd : Loc A x (fun y => (p y).val.2)

theorem finite_regular :
    RegularAt A (finiteRing c) p x ↔ RegFinite c A x p := by
  rw [finiteRing,regular_iff]
  exact ⟨fun h => ⟨h 0,h 1⟩,fun h i => by fin_cases i; exact h.fst; exact h.snd⟩

theorem reg_quad (a : T → K[X]) (h : ∀ y, a y = C ((a y).coeff 0) +
    C ((a y).coeff 1) * X + X^2)
    (h0 : Loc A x (fun y => (a y).coeff 0)) (h1 : Loc A x (fun y => (a y).coeff 1)) :
    PolyLoc A x a := by
  have fixed := PolyLoc.fixed A x (X : K[X])
  exact ((h0.C.add (h1.C.mul fixed)).add (fixed.pow 2)).change
    (Eventually.of_forall fun y => (h y).symm)

theorem datum_regular :
    RegularAt A (datumRing c) d x ↔ RegDatum c A x d := by
  rw [datumRing,regular_iff]
  constructor
  · intro h
    have fixed := PolyLoc.fixed A x (X : K[X])
    constructor
    · exact reg_quad _ (fun _ => (decode_quad c _).symm) (h 0) (h 1)
    · exact ((h 2).C.add ((h 3).C.mul fixed)).change
        (Eventually.of_forall fun _ => decode_lin c _)
    · exact ((((h 4).C.add ((h 5).C.mul fixed)).add ((h 6).C.mul (fixed.pow 2))).add
        ((PolyLoc.fixed A x (C c.f.leadingCoeff)).mul (fixed.pow 3))).change
        (Eventually.of_forall fun _ => decode_cube c _)
  · intro h i
    fin_cases i
    · exact h.a 0
    · exact h.a 1
    · exact h.v 0
    · exact h.v 1
    · exact h.w 0
    · exact h.w 1
    · exact h.w 2

theorem RegDatum.change {e : T → Datum c} (h : RegDatum c A x d)
    (g : ∀ᶠ y in around A x, d y = e y) : RegDatum c A x e :=
  (datum_regular c).mp (((datum_regular c).mpr h).change g)

theorem RegDatum.near (h : RegDatum c A x d) :
    ∀ᶠ y in around A x, RegDatum c A y d :=
  (regular_near _ ((datum_regular c).mpr h)).mono (fun _ h => (datum_regular c).mp h)

theorem RegFinite.near (h : RegFinite c A x p) :
    ∀ᶠ y in around A x, RegFinite c A y p :=
  (h.fst.near.and h.snd.near).mono fun _ z => ⟨z.1,z.2⟩

end ThetaSquare.Quintic
