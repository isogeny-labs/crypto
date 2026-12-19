import ChartDescent

/-! Splitting the effective pair above an arbitrary regular chart family. -/
noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K)

def disc (d : Datum c) := (d.a.coeff 1)^2 - 4*d.a.coeff 0

theorem Presents.coeffs {d : Datum c} {p q : Aff c} (h : Presents c d p q) :
    d.a.coeff 1 = -p.val.1-q.val.1 ∧ d.a.coeff 0 = p.val.1*q.val.1 := by
  rw [h.1]
  simp [u,base,sub_mul,mul_sub,coeff_sub,coeff_C,coeff_X,
    coeff_mul_X]

theorem Presents.disc {d : Datum c} {p q : Aff c} (h : Presents c d p q) :
    disc c d = (p.val.1 - q.val.1)^2 := by
  rw [Quintic.disc,(h.coeffs c).1,(h.coeffs c).2]
  ring

structure Ordered (d : T → Datum c) where
  base : T
  p : Aff c
  q : Aff c
  showPair : Presents c (d base) p q

variable {d : T → Datum c} (A : Coord K T)
def firstRoot (s : Ordered c d) : K := s.p.val.1
def orderedRing (d : T → Datum c) : Coord K (Ordered c d) :=
  rootRing A Ordered.base (firstRoot c)

variable {A} {s : Ordered c d} {x : T}

theorem ordered_base (s : Ordered c d) :
    RegularAt (orderedRing c A d) A Ordered.base s :=
  forget_regular _ _ _ _

theorem ordered_reg (r : RegDatum c A s.base d) :
    RegFinite c (orderedRing c A d) s Ordered.p ∧ RegFinite c (orderedRing c A d) s Ordered.q := by
  have a := ordered_base c (A := A) s
  have g := (datum_regular c).mp (((datum_regular c).mpr r).comp a)
  have b := root_regular A (Ordered.base (d := d)) (firstRoot c) s
  have m : Loc (orderedRing c A d) s (fun z => z.q.val.1) := by
    apply ((g.a 1).neg.sub b).change
    refine Eventually.of_forall fun y => ?_
    rw [(y.showPair.coeffs c).1,firstRoot]
    ring
  constructor
  · refine ⟨b,((g.v.eval 2 (fun z => Nat.lt_succ_of_le (d z.base).small) b).neg).change ?_⟩
    exact Eventually.of_forall fun z => by rw [firstRoot,z.showPair.eval c,neg_neg]
  · refine ⟨m,((g.v.eval 2 (fun z => Nat.lt_succ_of_le (d z.base).small) m).neg).change ?_⟩
    exact Eventually.of_forall fun z => by rw [(z.showPair.swap c).eval c,neg_neg]

variable [CharZero K] [IsAlgClosed K]

omit [CharZero K] [IsAlgClosed K] in
theorem open_disc (r : RegDatum c A x d) (e : disc c (d x) ≠ 0) :
    ∀ᶠ z in around A x, disc c (d z) ≠ 0 :=
  (((r.a 1).pow 2).sub ((Affine.const A x 4).mul (r.a 0))).ne e

theorem ordered_split (r : RegDatum c A x d) (e : disc c (d x) ≠ 0) :
    SplitAt A (orderedRing c A d) Ordered.base (firstRoot c) x := by
  apply root_split (r.a 0).neg (r.a 1).neg
  · intro y
    rw [(y.showPair.coeffs c).1,(y.showPair.coeffs c).2,firstRoot]
    ring
  · apply (open_disc c r e).mono
    intro z hn
    obtain ⟨p,q,h⟩ := find_pair c (d z)
    exact ⟨⟨z,p,q,h⟩,⟨z,q,p,h.swap c⟩,rfl,rfl,
      fun e => hn (by rw [h.disc c,show p.val.1 = q.val.1 from e]; simp)⟩

end ThetaSquare.Quintic
