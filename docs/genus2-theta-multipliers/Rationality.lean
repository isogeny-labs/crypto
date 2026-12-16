import Pullback

namespace ThetaWitness
open ThetaIntersection Lean.Grind
open ThetaCover.Diagram (mapZero mapNeg)
variable {d : Fin 3} {K H : Triple → Plane → Prop}
variable {l : DeckData d K} {t : DeckData (-d) H}
variable {b : Ambient l t} {s : Fin 3} {F : l.geom.Z → t.geom.Z}

namespace Ambient
variable (b : Ambient l t)

theorem jComm (x : l.geom.A) : l.ar.FA (b.ord.J x) = b.ord.J (l.ar.FA x) := by
  obtain ⟨y,rfl⟩ := b.ord.sevenths x
  rw [mapCoeff b.ord.add,b.ord.seven,mapCoeff l.ar.faAdd,mapCoeff b.ord.add,b.ord.seven]
  simp only [OrdinaryData.gap,AddCommGroup.sub_eq_add_neg,l.ar.faAdd,mapNeg l.ar.faAdd,
    b.ord.ops.commute]

theorem tComm (s : Fin 3) (x : l.geom.A) :
    l.ar.FA (b.T s x) = b.T s (l.ar.FA x) := by
  rw [b.expand,b.expand,l.ar.faAdd,mapCoeff l.ar.faAdd,mapCoeff l.ar.faAdd,b.jComm]

def twist (d : Fin 3) (v : Points l) : Points l :=
  if d=1 then l.ar.piPair v else ((l.ar.piPair v).2,(l.ar.piPair v).1)

theorem chartF (hd : d ≠ 0) (x : l.geom.A) (v : Points l) :
    l.ar.F (b.chart x v) = b.chart (l.ar.FA x) (twist (l:=l) d v) := by
  rw [chart,chart,l.geom.thetaSplit,l.geom.thetaSplit,l.ar.fAdd,l.ar.pullI,
    b.ord.ops.commute]
  rcases (show d=1 ∨ d=2 by omega) with he|he
  · rw [l.ar.splitF he]
    simp only [twist,he,ite_true,Arithmetic.piPair,mapCoeff l.ar.piAdd]
  · rw [l.ar.exchangedF he]
    simp only [twist,show d ≠ 1 by omega,ite_false,Arithmetic.piPair,mapCoeff l.ar.piAdd]

end Ambient

namespace Polarization
variable (a : Polarization b)
include a

theorem piDst (v : Points l) :
    t.ar.piPair (b.dst v) = b.dst (l.ar.piPair v) := by
  simp only [Arithmetic.piPair,Ambient.dst,a.equivD]

theorem prymF (hd : d ≠ 0) (v : Points l) :
    t.ar.F (t.geom.includeP (b.dst (b.alg.act (block d) v))) =
    t.geom.includeP (b.dst (b.alg.act (block d) (Ambient.twist (l:=l) d v))) := by
  rcases (show d=1 ∨ d=2 by omega) with he|he
  · rw [t.ar.exchangedF (by rw [he]; decide),a.piDst,b.alg.galois,
      show conjugate (block d) = mm (sym 0 1) (block d) by rw [he]; rfl,
      b.alg.compose,b.alg.swap,Ambient.twist,ite_eq_left he]
    rfl
  · rw [t.ar.splitF (by rw [he]; decide),a.piDst,b.alg.galois,
      show conjugate (block d) = mm (block d) (sym 0 1) by rw [he]; rfl,
      b.alg.compose,b.alg.swap,Ambient.twist,ite_eq_right (by omega)]

theorem imageF (hd : d ≠ 0) (s : Fin 3) (x : l.geom.A) (v : Points l) :
    t.ar.F (b.imageAt s x v) = b.imageAt s (l.ar.FA x) (Ambient.twist (l:=l) d v) := by
  rw [Ambient.imageAt,Ambient.imageAt,t.geom.thetaSplit,t.geom.thetaSplit,t.ar.fAdd,
    t.ar.pullI,a.equivA,b.tComm,a.prymF hd]

theorem rational (hd : d ≠ 0) (eq : Along b s F) (z : l.geom.Z) :
    t.ar.F (F z) = F (l.ar.F z) := by
  obtain ⟨x,v,rfl⟩ := a.onto z
  rw [b.chartF hd,eq,eq,a.imageF hd]

end Polarization

namespace Ambient
variable (b : Ambient l t)

def sub (v w : Points l) : Points l := (v.1-w.1,v.2-w.2)

theorem chartSub (x y : l.geom.A) (v w : Points l) :
    b.chart (x-y) (sub (l:=l) v w) = b.chart x v - b.chart y w := by
  simp only [chart,sub,IntModule.zsmul_sub]
  have ex : b.ord.ops.S (x-y) = b.ord.ops.S x - b.ord.ops.S y := by
    rw [AddCommGroup.sub_eq_add_neg,b.ord.ops.add,mapNeg b.ord.ops.add,AddCommGroup.sub_eq_add_neg]
  rw [ex,l.geom.thetaSub]

theorem imageSub (s : Fin 3) (x y : l.geom.A) (v w : Points l) :
    b.imageAt s (x-y) (sub (l:=l) v w) = b.imageAt s x v - b.imageAt s y w := by
  rw [imageAt,imageAt,imageAt,← t.geom.thetaSub]
  congr 1
  apply Prod.ext
  · simp only [T,AddCommGroup.sub_eq_add_neg,b.ord.evaluateAdd,mapNeg (b.ord.evaluateAdd _),
      b.add,mapNeg b.add]
  · let r := b.rows.align.rot
    change b.dst (r.act (block d) (sub (l:=l) v w)) = sub (l:=t)
      (b.dst (r.act (block d) v)) (b.dst (r.act (block d) w))
    have actSub : r.act (block d) (sub (l:=l) v w) =
        sub (l:=l) (r.act (block d) v) (r.act (block d) w) := by
      simp only [RotationData.act,sub,AddCommGroup.sub_eq_add_neg,r.valueAdd,
        mapNeg (r.valueAdd _),Prod.mk.injEq]
      constructor <;> grind
    rw [actSub]
    simp only [dst,sub,AddCommGroup.sub_eq_add_neg,b.rows.align.add,mapNeg b.rows.align.add]

end Ambient

namespace Polarization
variable (a : Polarization b)
include a

theorem chooseMap (ker : ∀ x v, b.chart x v = 0 → b.imageAt s x v = 0) :
    ∃ f, Along b s f := by
  have onto (z : l.geom.Z) : ∃ p : l.geom.A × Points l, b.chart p.1 p.2 = z := by
    obtain ⟨x,v,h⟩ := a.onto z
    exact ⟨(x,v),h⟩
  let lift := fun z => Classical.choose (onto z)
  refine ⟨fun z => b.imageAt s (lift z).1 (lift z).2,?_⟩
  intro x v
  let p := lift (b.chart x v)
  have hp : b.chart p.1 p.2 = b.chart x v := Classical.choose_spec (onto _)
  have eq := ker (p.1-x) (Ambient.sub (l:=l) p.2 v) (by
    rw [b.chartSub,hp,AddCommGroup.sub_eq_add_neg,AddCommGroup.add_neg_cancel])
  rw [b.imageSub] at eq
  change b.imageAt s p.1 p.2 = _
  exact (show ∀ u w : t.geom.Z, u-w=0 → u=w by intro u w h; grind) _ _ eq

theorem additive (eq : Along b s F) (z w : l.geom.Z) : F (z+w) = F z + F w := by
  have diff (x y : l.geom.Z) : F (x-y) = F x - F y := by
    obtain ⟨i,v,rfl⟩ := a.onto x
    obtain ⟨j,u,rfl⟩ := a.onto y
    rw [← b.chartSub,eq,b.imageSub,eq,eq]
  have h := diff (z+w) w
  rw [show z+w-w=z by grind] at h
  exact (show ∀ x y z : t.geom.Z, x=y-z → y=x+z by intro x y z h; grind) _ _ _ h

end Polarization

namespace Polarization
variable (a : Polarization b)

/-- The three columns after precomposition with the source chart are
    represented by geometric homomorphisms with adjoints. -/
def Columns (f : l.geom.Z → t.geom.Z) : Prop :=
  (∃ u, a.ell.law.rel .A .W (fun x => f (l.geom.i (b.ord.ops.S x))) u) ∧
  (∃ v, a.ell.law.rel .D .W (fun y => f (l.geom.includeP ((6:Int) • y,0))) v) ∧
  (∃ w, a.ell.law.rel .D .W (fun z => f (l.geom.includeP (0,(6:Int) • z))) w)

theorem columns (eq : Along b s F) : a.Columns F := by
  have first := a.ell.law.comp (a.ell.law.comp (a.signed s) a.identify) a.ordinary'
  refine ⟨⟨_,a.ell.law.changeMaps first (fun x => (eq.ordinary x).symm) (fun _ => rfl)⟩,?_,?_⟩
  · refine ⟨_,a.ell.law.changeMaps (a.ell.targetColumn b.ord.ops a.piOnto
      (block d).1 (block d).2.2.1) ?_ (fun _ => rfl)⟩
    intro x
    have h := eq.prym (x,0)
    change F (l.geom.includeP ((6:Int) • x,(6:Int) • (0:l.geom.D))) =
        t.geom.includeP (b.dst (b.rows.align.rot.act (block d) (x,0))) at h
    rw [b.rows.align.rot.first,IntModule.zsmul_zero] at h
    exact h.symm
  · refine ⟨_,a.ell.law.changeMaps (a.ell.targetColumn b.ord.ops a.piOnto
      (block d).2.1 (block d).2.2.2) ?_ (fun _ => rfl)⟩
    intro x
    have h := eq.prym (0,x)
    change F (l.geom.includeP ((6:Int) • (0:l.geom.D),(6:Int) • x)) =
        t.geom.includeP (b.dst (b.rows.align.rot.act (block d) (0,x))) at h
    rw [b.rows.align.rot.second,IntModule.zsmul_zero] at h
    exact h.symm

end Polarization

#print axioms Ambient.jComm
#print axioms Ambient.tComm
#print axioms Ambient.chartF
#print axioms Polarization.piDst
#print axioms Polarization.prymF
#print axioms Polarization.imageF
#print axioms Polarization.rational
#print axioms Ambient.chartSub
#print axioms Ambient.imageSub
#print axioms Polarization.chooseMap
#print axioms Polarization.additive
#print axioms Polarization.columns

end ThetaWitness
