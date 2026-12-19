import ScalarGerms
import SpecValues

/-! Pull a local section on a spectrum back to a fraction in an
algebra of coordinates. No assertion that all characters are evaluations
is necessary for this direction. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))

theorem affine_fraction [IsAffine X] {V : X.Opens} (p : Point k)
    (m : place k p ∈ V) (s : Γ(X, V)) :
    ∃ a b : Γ(X, ⊤), value k p b ≠ 0 ∧
      ∀ q : Point k, value k q b ≠ 0 → ∃ j : place k q ∈ V,
        value k q a = value k q b * openValue k q j s := by
  obtain ⟨f,i,h⟩ := (isAffineOpen_top X).exists_basicOpen_le
    (V := V) ⟨_,m⟩ True.intro
  let t := X.presheaf.map (homOfLE i).op s
  obtain ⟨n,w,r⟩ := IsLocalization.Away.surj f t
  refine ⟨w*f,f^(n+1),by rw [map_pow]; exact pow_ne_zero _ ((value_ne k p f).mp h),?_⟩
  intro q j
  rw [map_pow] at j
  have y : place k q ∈ X.basicOpen f := (value_ne k q f).mpr
    (fun e => j (by rw [e,zero_pow (Nat.succ_ne_zero _)]))
  have d (a : Γ(X, ⊤)) : openValue k q y (algebraMap Γ(X, ⊤) Γ(X, X.basicOpen f) a) =
      value k q a :=
    (openValue_restrict k q y le_top a).trans (DFunLike.congr_fun (openValue_top k q _) a)
  have l := congrArg (openValue k q y) r
  have e : openValue k q y t = openValue k q (i y) s := openValue_restrict k q y i s
  rw [map_mul,map_pow,d,d,e] at l
  refine ⟨i y,?_⟩
  rw [map_mul,map_pow,pow_succ,← l]
  ring

end ThetaSquare.Geometric
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {D : Type} (R : Affine.Coord K D)

def space : OverK K := Over.mk (toField K R)

def evalPoint (z : D) : FieldPoint (space R) := (toPoint _).symm (evaluated R z)

theorem eval_mem (s : Γ(Spec (CommRingCat.of R), ⊤)) :
    (fun z => value (toField K R) (evaluated R z) s) ∈ R := by
  obtain ⟨a,rfl⟩ := (ConcreteCategory.bijective_of_isIso (Scheme.ΓSpecIso (CommRingCat.of R)).inv).surjective s
  have e (z : D) : asHom (evaluated R z) = Affine.atPoint R z := by
    apply AlgHom.ext
    intro t
    exact ConcreteCategory.congr_hom
      (Spec.preimage_map (CommRingCat.ofHom (Affine.atPoint R z).toRingHom)) t
  have j (z : D) : value _ (evaluated R z) ((Scheme.ΓSpecIso (CommRingCat.of R)).inv a) =
      (show R from a).val z := (spec_value (evaluated R z) a).trans (DFunLike.congr_fun (e z) a)
  exact (funext j).symm ▸ (show R from a).property

theorem fraction_at {f : FieldPoint (space R) → K} {z : D}
    (h : ScalarAt f (evalPoint R z)) : Affine.Loc R z (f ∘ evalPoint R) := by
  obtain ⟨_,m,s,t⟩ := h
  obtain ⟨a,b,e,l⟩ := affine_fraction (toField K R) (evaluated R z) m s
  refine ⟨_,R.mul_mem (eval_mem R b) (eval_mem R b),mul_ne_zero e e,?_⟩
  have i : (fun x => value _ (evaluated R x) b) *
      ((fun x => value _ (evaluated R x) b) * (f ∘ evalPoint R)) =
      (fun x => value _ (evaluated R x) b) * (fun x => value _ (evaluated R x) a) := by
    funext x
    simp only [Pi.mul_apply,Function.comp_apply]
    by_cases n : value _ (evaluated R x) b = 0
    · rw [n,zero_mul,zero_mul]
    obtain ⟨j,o⟩ := l (evaluated R x) n
    exact congrArg (value _ (evaluated R x) b * ·)
      (o.trans (congrArg (value _ (evaluated R x) b * ·) (t (evalPoint R x) j))).symm
  rw [mul_assoc, i]
  exact R.mul_mem (eval_mem R b) (eval_mem R a)

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.fraction_at
