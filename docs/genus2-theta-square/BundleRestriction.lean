import PullTensor
import SurfaceClasses
import LineLaw
import AbelScheme

/-! Additive restriction from the surface to the completed curve by any morphism. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Scheme.Modules

omit [CharZero K] [IsAlgClosed K] in
def curveProduct (M N : (scheme c).Modules) (m : RankOne M) (n : RankOne N) :
    TensorObject M N :=
  let x := all_modules c M m
  let y := all_modules c N n
  (show TensorObject (lineModule c x.choose) (lineModule c y.choose) from
    ⟨_,_,lineTensor c _ _⟩).change x.choose_spec.some y.choose_spec.some

variable (f : scheme c ⟶ jacScheme c)

def restrictValue (A : PicJ c) : Pic c × ℤ :=
  lineClasses c (lineClass _ (Sections.rank_pullback f
    (cartierRank c (class_onto c A).choose)))

theorem restrict_cartier (D : Cartier c) :
    restrictValue c f (divisorClass c D) = lineClasses c
      (lineClass _ (Sections.rank_pullback f (cartierRank c D))) := by
  apply congrArg (lineClasses c)
  apply (lineClass_eq _ _ _ _).mpr
  exact ⟨(pullback f).mapIso (cartierIso c _ _ (class_onto c _).choose_spec)⟩

theorem restrict_add (a b : PicJ c) :
    restrictValue c f (a+b) = restrictValue c f a + restrictValue c f b := by
  obtain ⟨D,rfl⟩ := class_onto c a
  obtain ⟨E,rfl⟩ := class_onto c b
  rw [← class_mul,restrict_cartier,restrict_cartier,restrict_cartier]
  let m := Sections.rank_pullback f (cartierRank c D)
  let n := Sections.rank_pullback f (cartierRank c E)
  let S := curveProduct c _ _ m n
  have r := Sections.tensor_rank m n S
  refine Eq.trans ?_ (class_tensor c _ _ _ m n r S.pair S.universal)
  exact congrArg (lineClasses c) ((lineClass_eq _ _ _ _).mpr
    (Sections.pull_tensor f (cartierRank c D) (cartierRank c E) (tensorCartier c D E) S))

def restriction : PicJ c →+ Pic c × ℤ where
  toFun := restrictValue c f
  map_add' := restrict_add c f
  map_zero' := by
    have e := restrict_add c f 0 0
    rw [add_zero] at e
    exact (add_left_cancel (e.symm.trans (add_zero _).symm))

theorem restriction_module (M : (jacScheme c).Modules) (m : RankOne M) :
    restriction c f (surfaceClasses c (lineClass M m)) =
      lineClasses c (lineClass _ (Sections.rank_pullback f m)) := by
  obtain ⟨D,⟨e⟩⟩ := surface_all_modules c M m
  have a : lineClass M m = surfaceBundle c D := (lineClass_eq _ _ _ _).mpr ⟨e⟩
  rw [a,surfaceClasses_bundle]
  exact (restrict_cartier c f D).trans (congrArg (lineClasses c)
    ((lineClass_eq _ _ _ _).mpr ⟨(pullback f).mapIso e.symm⟩))

def abelPull : PicJ c →+ Pic c × ℤ := restriction c (abelMap c)
def degreeOn : PicJ c →+ ℤ := (AddMonoidHom.snd _ _).comp (abelPull c)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.restriction_module
#print axioms ThetaSquare.Quintic.abelPull
#print axioms ThetaSquare.Quintic.degreeOn
