import Rationality

/-! An integral return map for the three-column chart. -/
namespace ThetaWitness
open ThetaIntersection Lean.Grind
open ThetaCover.Diagram (mapZero mapNeg)
variable {d : Fin 3} {K H : Triple → Plane → Prop}
variable {l : DeckData d K} {t : DeckData (-d) H}
variable {b : Ambient l t}

namespace Ambient
variable (b : Ambient l t)

def returnMap (z : l.geom.Z) : l.geom.Product :=
  ((2:Int) • b.ord.ops.S (l.geom.back z).1, (l.geom.back z).2)

theorem returnChart (x : l.geom.A) (v : Points l) :
    b.returnMap (b.chart x v) = ((18:Int) • x, (18:Int) • v.1, (18:Int) • v.2) := by
  rw [returnMap,chart,l.geom.backTheta]
  simp only [b.ord.ops.add,b.ord.ops.square,Prod.mk.injEq]
  refine ⟨?_,?_,?_⟩ <;> grind

theorem chartReturn (tr : l.geom.ReflectionTrace) (z : l.geom.Z) :
    b.chart (b.returnMap z).1 (b.returnMap z).2 = (18:Int) • z := by
  have six (x : l.geom.A) (y w : l.geom.D) :
      l.geom.theta ((6:Int) • x,(6:Int) • y,(6:Int) • w) =
        (6:Int) • l.geom.theta (x,y,w) := by
    have e := l.geom.thetaAdd x x y y w w
    have twice : ∀ {X : Type} [IntModule X] (x : X), (6:Int) • x =
        (x+x)+(x+x)+(x+x) := by intro X _ x; grind
    rw [twice,twice,twice,l.geom.thetaTriple,e,twice]
  have ordinary (x : l.geom.A) :
      b.ord.ops.S ((2:Int) • b.ord.ops.S x) = (6:Int) • x := by
    rw [mapCoeff b.ord.ops.add,b.ord.ops.square]; grind
  rw [chart,returnMap,ordinary,six,l.geom.thetaBack tr]
  grind

end Ambient

namespace Polarization
variable (a : Polarization b)

theorem multiple {F : l.geom.Z → t.geom.Z}
    (add : ∀ x y, F (x+y) = F x + F y) (col : a.Columns F) :
    ∃ g, a.ell.law.rel .Z .W (fun z => F ((18:Int) • z)) g := by
  obtain ⟨⟨u,hu⟩,⟨v,hv⟩,⟨w,hw⟩⟩ := col
  let L := a.ell.law
  have ordinary := L.scale (L.comp (L.swap a.ordinary) a.real) 2
  have y := L.swap a.ell.srcOne
  have z := L.swap a.ell.srcTwo
  have left := L.sum (L.sum y y) z
  have right := L.sum (L.sum y z) z
  have total := L.sum (L.sum (L.comp ordinary hu) (L.comp left hv)) (L.comp right hw)
  refine ⟨_,L.changeMaps total ?_ (fun _ => rfl)⟩
  intro x
  rw [← b.chartReturn a.reflection,b.chartSplit,add,add]
  rfl

end Polarization

namespace Ambient
variable (b : Ambient l t)

/-- It suffices to test the first elliptic coordinate of the kernel. -/
theorem scalarRequired (n : Int)
    (kills : ∀ x v, b.chart x v = 0 → n • v.1 = 0) : n%18 = 0 := by
  let c := b.rows.align
  have even : n%2 = 0 := by
    have hx : b.chart 0 (c.rot.R,0) = 0 := by
      have six : (6:Int) • c.rot.R = 0 := by
        rw [show (6:Int)=3*2 by decide,IntModule.mul_zsmul,
          show (2:Int) • c.rot.R = 0 by have := c.rot.double; grind,IntModule.zsmul_zero]
      rw [chart,mapZero b.ord.ops.add,six,IntModule.zsmul_zero,
        l.geom.thetaOrigin,mapZero l.geom.iAdd]
    have hr := kills _ _ hx
    exact ((c.rot.pairTwo b.ord.ops n 0).mp (by
      rw [combine,IntModule.zero_zsmul,AddCommMonoid.add_zero]; exact hr)).1
  obtain ⟨r⟩ := c.existsPair b.ord.ops b.rows.third
  obtain ⟨a,ha⟩ := everyAnti l b.ord.ops.hd (0,1)
  obtain ⟨u,hu⟩ := b.ord.thirds a
  obtain ⟨y,hy⟩ := sixthRoot (s:=l) b.rows.third (l.ell (0,1))
  have hz : b.chart (b.ord.ops.S u) (y,-y) = 0 := by
    rw [chart,b.ord.ops.square,hu,IntModule.zsmul_neg,hy,ha]
  have ny : n • y = 0 := kills _ _ hz
  have test (k : Int) (hk : (6:Int) ∣ k*n) : (k*n/6)%3 = 0 := by
    have e : (k*n/6) • l.ell (0,1) = 0 := by
      rw [← hy,← IntModule.mul_zsmul,Int.ediv_mul_cancel hk,IntModule.mul_zsmul,ny,IntModule.zsmul_zero]
    have val := r.kerThree 0 (k*n/6)
    apply (val.mp ?_).2
    rw [r.three]
    rw [ellScalar (s:=l)] at e
    have eq : ∀ t : Fin 3, timesPlane t (0,1) = (0,t) := by decide
    rw [eq] at e
    exact e
  have div3 := test 6 (by omega)
  have div9 := test 1 (by omega)
  omega

theorem kernelKilled (x : l.geom.A) (v : Points l) (ker : b.chart x v = 0) :
    (18:Int) • x = 0 ∧ (18:Int) • v.1 = 0 ∧ (18:Int) • v.2 = 0 := by
  have eq := b.returnChart x v
  rw [ker] at eq
  have zero : b.returnMap 0 = (0,0,0) := by
    simp only [returnMap,ThetaCover.Diagram.back,ThetaCover.Diagram.adjoint,
      mapZero l.geom.uAdd,mapZero l.geom.deckAdd,mapZero l.geom.vAdd,
      mapZero b.ord.ops.add,IntModule.zsmul_zero,AddCommMonoid.zero_add]
  rw [zero] at eq
  simpa only [Prod.mk.injEq] using eq.symm

theorem kernelExponent (n : Int) :
    (∀ x v, b.chart x v = 0 → n • x = 0 ∧ n • v.1 = 0 ∧ n • v.2 = 0) ↔ 18 ∣ n := by
  constructor
  · intro h
    exact Int.dvd_iff_emod_eq_zero.mpr (b.scalarRequired n (fun x v e => (h x v e).2.1))
  · intro h x v e
    obtain ⟨i,j,k⟩ := b.kernelKilled x v e
    rw [← Int.ediv_mul_cancel h]
    simp only [IntModule.mul_zsmul,i,j,k,IntModule.zsmul_zero,and_self]

end Ambient

#print axioms Ambient.kernelKilled
#print axioms Ambient.kernelExponent
#print axioms Ambient.returnChart
#print axioms Ambient.chartReturn
#print axioms Polarization.multiple
#print axioms Ambient.scalarRequired

end ThetaWitness
