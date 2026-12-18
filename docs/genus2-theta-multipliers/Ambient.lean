import Sixth
import Ordinary
import Surface

namespace ThetaWitness
open ThetaIntersection Lean.Grind
variable {d : Fin 3} {K H : Triple → Plane → Prop}

/-- The four entries of the proposed Prym block, in the same sixfold
    quaternion convention as for competitors. -/
structure PrymBlock (l : DeckData d K) (t : DeckData (-d) H) where
  align : Alignment l t
  third : ∀ x : l.geom.D, ∃ y, x = y+y+y
  f11 : l.geom.D → t.geom.D
  f12 : l.geom.D → t.geom.D
  f21 : l.geom.D → t.geom.D
  f22 : l.geom.D → t.geom.D
  add11 : ∀ x y, f11 (x+y) = f11 x + f11 y
  add12 : ∀ x y, f12 (x+y) = f12 x + f12 y
  add21 : ∀ x y, f21 (x+y) = f21 x + f21 y
  add22 : ∀ x y, f22 (x+y) = f22 x + f22 y
  aa : align.Represents (block d).1 f11
  bb : align.Represents (block d).2.1 f12
  cc : align.Represents (block d).2.2.1 f21
  ll : align.Represents (block d).2.2.2 f22

variable {l : DeckData d K} {t : DeckData (-d) H}

def PrymBlock.apply (b : PrymBlock l t) (v : l.geom.D × l.geom.D) :=
  (b.f11 v.1 + b.f12 v.2,b.f21 v.1 + b.f22 v.2)

theorem PrymBlock.anti (b : PrymBlock l t) (a : Factors l) (hd : d ≠ 0) (z : Plane) :
    b.apply (l.ell z,-l.ell z) = (t.ell (prym d z),-t.ell (prym d z)) := by
  obtain ⟨r⟩ := b.align.existsPair a b.third
  have eq := antiAction d hd z
  have top := (liftValue (difference (b.align.entry a r b.aa) (b.align.entry a r b.bb)) z).2
  have bot := (liftValue (difference (b.align.entry a r b.cc) (b.align.entry a r b.ll)) z).2
  change b.f11 (l.ell z) - b.f12 (l.ell z) = t.ell (onAnti (block d) z).1.2 at top
  change b.f21 (l.ell z) - b.f22 (l.ell z) = t.ell (onAnti (block d) z).2.2 at bot
  rw [eq] at top bot
  simp only [apply,ThetaCover.Diagram.mapNeg b.add12,ThetaCover.Diagram.mapNeg b.add22,
    ← AddCommGroup.sub_eq_add_neg,top,bot]
  exact Prod.ext rfl (negChart (b.align.target (r.frame a)) _).symm

/-- Identify one ordinary point and commute with Frobenius. This will
    force the exchange of both coordinate blocks on all of A[3]. -/
structure Ambient (l : DeckData d K) (t : DeckData (-d) H) where
  surface : Surface l
  ident : l.geom.A → t.geom.A
  add : ∀ x y, ident (x+y) = ident x + ident y
  equivA : ∀ x, t.ar.FA (ident x) = ident (l.ar.FA x)
  seed : ident l.ar.seed.x = t.ar.seed.x
  alignment : Alignment l t
  third : ∀ x : l.geom.D, ∃ y, x = y+y+y

namespace Ambient
variable (b : Ambient l t)

theorem basis (v : V3) : b.ident (l.ar.read v) = t.ar.read (v.2,v.1) :=
  l.ar.seed.swap t.ar.seed b.add b.equivA b.seed d v

abbrev ord : OrdinaryData l := b.surface.ordinary

theorem blockEntries (d : Fin 3) :
    entryOK (block d).1 ∧ entryOK (block d).2.1 ∧
    entryOK (block d).2.2.1 ∧ entryOK (block d).2.2.2 := by
  revert d; decide

noncomputable def rows : PrymBlock l t := by
  have h := blockEntries d
  have a := b.alignment.divide b.ord.ops b.third h.1
  have c := b.alignment.divide b.ord.ops b.third h.2.1
  have e := b.alignment.divide b.ord.ops b.third h.2.2.1
  have f := b.alignment.divide b.ord.ops b.third h.2.2.2
  exact ⟨b.alignment,b.third,Classical.choose a,Classical.choose c,
    Classical.choose e,Classical.choose f,
    (Classical.choose_spec a).1,(Classical.choose_spec c).1,
    (Classical.choose_spec e).1,(Classical.choose_spec f).1,
    (Classical.choose_spec a).2,(Classical.choose_spec c).2,
    (Classical.choose_spec e).2,(Classical.choose_spec f).2⟩

noncomputable def move (s : Fin 3) (x : l.geom.Product) : t.geom.Product :=
  (b.ident (b.ord.evaluate (numerator d s) x.1),b.rows.apply x.2)

theorem transfer (hd : d ≠ 0) (s : Fin 3) (w : Lift) (z : Plane) :
    b.move s (b.ord.roots.chart.point w z) =
      (b.ident (b.ord.roots.read (image s w)),t.ell (prym d z),-t.ell (prym d z)) := by
  change (b.ident (b.ord.evaluate (numerator d s) (b.ord.roots.read w)),
    b.rows.apply (l.ell z,-l.ell z)) = _
  rw [Roots.imageRead,b.rows.anti b.ord.ops hd]

theorem vanish (hd : d ≠ 0) (s : Fin 3) (w : Lift) (z : Plane)
    (target : graphAt H ((image s w).2,(image s w).1) (prym d z)) :
    t.geom.theta (b.move s (b.ord.roots.chart.point w z)) = 0 := by
  obtain ⟨i,j,k,he,hk⟩ := target
  have ef : image s w = ThetaTwist.inc ((0,k),(i,j)) :=
    congrArg (fun x : Lift => (x.2,x.1)) he
  rw [b.transfer hd,ef,Roots.incRead,b.basis]
  exact (t.coords _ _).mp hk

end Ambient


#print axioms PrymBlock.anti
#print axioms Ambient.basis
#print axioms Ambient.blockEntries
#print axioms Ambient.rows
#print axioms Ambient.transfer
#print axioms Ambient.vanish

end ThetaWitness
