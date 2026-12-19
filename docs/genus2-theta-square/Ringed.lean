import AffineFunctions
import Mathlib.AlgebraicGeometry.Scheme

/-!
Use a common generic point to glue regular functions as a sheaf of rings.
An open embedding of a spectrum is an affine chart if the local rings
agree within the fixed field of rational functions.
-/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
open TopCat TopCat.Presheaf
namespace ThetaSquare.Functions

variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)

structure Generic (X : TopCat) where
  pt : X
  common : ∀ (U : Opens X) (_x : U), pt ∈ U

def presheaf : TopCat.Presheaf CommRingCat X where
  obj U := CommRingCat.of (ringOn L U.unop)
  map i := CommRingCat.ofHom (restrict L i.unop.le)

def localFunctions (η : Generic X) : LocalPredicate (fun _ : X => F) where
  pred {U} f := f ∈ ringOn L U
  res := fun i f h => (restrict L i.le ⟨f,h⟩).property
  locality := by
    intro U f h
    constructor
    · intro x y
      obtain ⟨V,hx,i,hi⟩ := h x
      obtain ⟨W,hy,j,hj⟩ := h y
      exact (hi.1 ⟨_,hx⟩ ⟨η.pt,η.common V ⟨_,hx⟩⟩).trans
        (hj.1 ⟨η.pt,η.common W ⟨_,hy⟩⟩ ⟨_,hy⟩)
    · intro x
      obtain ⟨V,hx,i,hi⟩ := h x
      exact hi.2 ⟨_,hx⟩

def forgetIso (η : Generic X) : presheaf L ⋙ forget CommRingCat ≅
    (subsheafToTypes (localFunctions L η)).obj :=
  NatIso.ofComponents (fun _ => Iso.refl _) (by intros; rfl)

def space (η : Generic X) : SheafedSpace CommRingCat where
  carrier := X
  presheaf := presheaf L
  IsSheaf := (TopCat.Presheaf.isSheaf_iff_isSheaf_comp _ _).mpr
    (TopCat.Presheaf.isSheaf_of_iso (forgetIso L η).symm
      (subsheafToTypes (localFunctions L η)).property)


section Transfer
variable {Y : TopCat} (N : Y → Subring F) (U : Opens X) (V : Opens Y)
    (b : V ≃ U) (compat : ∀ q : V, L (b q).val = N q.val)

def transfer (compat : ∀ q : V, L (b q).val = N q.val) :
    ringOn L U ≃+* ringOn N V where
  toFun s := ⟨fun q => s.val (b q),fun _ _ => s.property.1 _ _,fun q => by
    rw [← compat]
    exact s.property.2 _⟩
  invFun s := ⟨fun p => s.val (b.symm p),fun _ _ => s.property.1 _ _,fun p => by
    have h := compat (b.symm p)
    rw [b.apply_symm_apply] at h
    rw [h]
    exact s.property.2 _⟩
  left_inv s := Subtype.ext (funext fun p => congrArg s.val (b.apply_symm_apply p))
  right_inv s := Subtype.ext (funext fun q => congrArg s.val (b.symm_apply_apply q))
  map_add' _ _ := rfl
  map_mul' _ _ := rfl

end Transfer

variable {R : Type} [CommRing R] [IsDomain R] [Algebra R F] [IsFractionRing R F]
variable (W : Opens X) (e : PrimeSpectrum R ≃ₜ W)

def pre (V : Opens W) : Opens (PrimeSpectrum R) := ⟨e ⁻¹' V,e.continuous.isOpen_preimage _ V.isOpen⟩

def up (V : Opens W) : Opens X := W.isOpenEmbedding.functor.obj V

def onOpen (V : Opens W) : pre W e V ≃ up W V where
  toFun p := ⟨(e p.val).val,e p.val,p.property,rfl⟩
  invFun q := ⟨e.symm ⟨q.val,by
    obtain ⟨p,_,h⟩ := q.property
    exact h ▸ p.property⟩,by
    obtain ⟨⟨p,_⟩,hp,h⟩ := q.property
    change e (e.symm _) ∈ V
    rw [e.apply_symm_apply]
    change p = q.val at h
    subst p
    exact hp⟩
  left_inv p := Subtype.ext (e.symm_apply_apply _)
  right_inv q := by
    apply Subtype.ext
    dsimp only
    rw [e.apply_symm_apply]

variable (matchLocal : ∀ P, L (e P).val = Chart.localRing F P)

def chartEquiv (matchLocal : ∀ P, L (e P).val = Chart.localRing F P) (V : Opens W) :
    ringOn L (up W V) ≃+* Chart.Sec (pre W e V) :=
  (transfer (Y := PrimeSpectrum.Top R) L (Chart.localRing F) (up W V) (pre W e V) (onOpen W e V) (fun p => matchLocal p.val)).trans
    (Chart.equivalence F (pre W e V)).symm

theorem chartEval (V : Opens W) (s : ringOn L (up W V)) :
    Chart.equivalence F (pre W e V) (chartEquiv L W e matchLocal V s) =
      transfer (Y := PrimeSpectrum.Top R) L (Chart.localRing F) (up W V) (pre W e V)
        (onOpen W e V) (fun p => matchLocal p.val) s :=
  (Chart.equivalence F (pre W e V)).apply_symm_apply _

def chartHomeo : PrimeSpectrum.Top R ≅ (TopCat.of W) := TopCat.isoOfHomeo e

def chartIso (η : Generic X) (matchLocal : ∀ P, L (e P).val = Chart.localRing F P) :
    (space L η).restrict W.isOpenEmbedding ≅ Spec.sheafedSpaceObj (CommRingCat.of R) := by
  apply SheafedSpace.isoMk
  apply Iso.symm
  apply PresheafedSpace.isoOfComponents (chartHomeo W e)
  apply Iso.symm
  refine NatIso.ofComponents (fun V =>
    (chartEquiv L W e matchLocal V.unop).toCommRingCatIso) ?_
  intro V U i
  apply ConcreteCategory.hom_ext
  intro s
  apply (Chart.equivalence F (pre W e U.unop)).injective
  let j : pre W e U.unop ⟶ pre W e V.unop := homOfLE (fun _ h => i.unop.le h)
  change Chart.equivalence F _ (chartEquiv L W e matchLocal U.unop
    (restrict L (W.isOpenEmbedding.functor.map i.unop).le s)) =
    Chart.equivalence F _ ((structureSheafInType R R).obj.map j.op
      (chartEquiv L W e matchLocal V.unop s))
  rw [Chart.natural]
  exact (chartEval L W e matchLocal U.unop (restrict L (W.isOpenEmbedding.functor.map i.unop).le s)).trans
    (congrArg (restrict (Chart.localRing F) j.le) (chartEval L W e matchLocal V.unop s).symm)

/-- A chart test formulated solely in terms of open embeddings and local rings. -/
theorem affine_open (η : Generic X) (j : PrimeSpectrum R → X)
    (hj : Topology.IsOpenEmbedding j)
    (matchAt : ∀ P, L (j P) = Chart.localRing F P) (x : X) (hx : x ∈ Set.range j) :
    ∃ U : OpenNhds x, Nonempty
      ((space L η).restrict U.isOpenEmbedding ≅ Spec.sheafedSpaceObj (CommRingCat.of R)) := by
  let V : Opens X := ⟨Set.range j,hj.isOpen_range⟩
  exact ⟨⟨V,hx⟩,⟨chartIso L V hj.isEmbedding.toHomeomorph η matchAt⟩⟩

end ThetaSquare.Functions

namespace ThetaSquare
open AlgebraicGeometry.PresheafedSpace

def AffineCover (S : SheafedSpace CommRingCat.{0}) : Prop :=
  ∀ x : S, ∃ (U : OpenNhds x) (A : CommRingCat.{0}),
    Nonempty (S.restrict U.isOpenEmbedding ≅ Spec.sheafedSpaceObj A)

def asLocal (S : SheafedSpace CommRingCat.{0}) (h : AffineCover S) : LocallyRingedSpace where
  toSheafedSpace := S
  isLocalRing x := by
    obtain ⟨U,A,⟨e⟩⟩ := h x
    let q : U.val := ⟨x,U.property⟩
    let w := (SheafedSpace.forgetToPresheafedSpace.mapIso e)
    let t := (stalkMap.stalkIso w q) ≪≫
      S.toPresheafedSpace.restrictStalkIso U.isOpenEmbedding q
    apply @RingEquiv.isLocalRing _ _ _
      ((Spec.locallyRingedSpaceObj A).isLocalRing (w.hom.base q))
    exact t.commRingCatIsoToRingEquiv

def asScheme (S : SheafedSpace CommRingCat.{0}) (h : AffineCover S) : Scheme where
  toLocallyRingedSpace := asLocal S h
  local_affine x := by
    obtain ⟨U,A,⟨e⟩⟩ := h x
    exact ⟨U,A,⟨LocallyRingedSpace.isoOfSheafedSpaceIso e⟩⟩

end ThetaSquare
#print axioms ThetaSquare.Functions.chartIso
#print axioms ThetaSquare.asScheme
