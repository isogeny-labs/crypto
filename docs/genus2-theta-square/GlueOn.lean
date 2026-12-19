import BasisMaps

/-! Glue maps given on the members of an open cover of a scheme. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}

theorem local_ext {s t : Sec M U}
    (h : ∀ x : U, ∃ V : X.Opens, ∃ i : V ≤ U, x.val ∈ V ∧ res M i s = res M i t) :
    s = t := by
  choose V i m e using h
  apply (ust M).eq_of_locally_eq' V U (fun x => homOfLE (i x)) _ s t e
  intro x hx
  exact (le_iSup V ⟨x,hx⟩ : V _ ≤ _) (m ⟨x,hx⟩)

namespace On

structure Cover (M N : X.Modules) where
  chart : X → X.Opens
  mem : ∀ p, p ∈ chart p
  part : ∀ p, On M N (chart p)
  agree : ∀ p q V (i : V ≤ chart p) (j : V ≤ chart q) s,
    (part p).app V i s = (part q).app V j s

namespace Cover
variable (D : Cover M N)

def Matches (s : Sec M U) (t : Sec N U) : Prop :=
  ∀ p V (i : V ≤ U) (j : V ≤ D.chart p),
    res N i t = (D.part p).app V j (res M i s)

theorem exists_match (s : Sec M U) : ∃ t, D.Matches s t := by
  let B := fun p => U ⊓ D.chart p
  have h : U ≤ iSup B := fun p hp => (le_iSup B p : B p ≤ _) ⟨hp,D.mem p⟩
  let e : ∀ p, Sec N (B p) := fun p => (D.part p).app (B p) inf_le_right (res M inf_le_left s)
  have r (p : X) V (i : V ≤ B p) : res N i (e p) =
      (D.part p).app V (i.trans inf_le_right) (res M (i.trans inf_le_left) s) := by
    unfold e
    rw [(D.part p).natural,res_res]
  have ok : TopCat.Presheaf.IsCompatible (ust N).obj B e := by
    intro p q
    let V := B p ⊓ B q
    change res N (show V ≤ B p from inf_le_left) (e p) =
      res N (show V ≤ B q from inf_le_right) (e q)
    rw [r,r]
    apply D.agree
  obtain ⟨t,ht,_⟩ := (ust N).existsUnique_gluing' B U (fun _ => homOfLE inf_le_left) h e ok
  refine ⟨t,fun p V i j => ?_⟩
  have l : V ≤ B p := le_inf i j
  have a : res N (show B p ≤ U from inf_le_left) t = e p := ht p
  exact (res_res (M := N) (show B p ≤ U from inf_le_left) l (show Sec N U from t)).symm.trans
    ((congrArg (res N l) a).trans (r p V l))

def applyTo (s : Sec M U) : Sec N U := (D.exists_match s).choose

theorem spec (s : Sec M U) : D.Matches s (D.applyTo s) := (D.exists_match s).choose_spec

theorem test {s t : Sec N U}
    (h : ∀ p V (i : V ≤ U) (_ : V ≤ D.chart p), res N i s = res N i t) : s = t :=
  local_ext fun x => ⟨_,inf_le_left,⟨x.property,D.mem x⟩,h _ _ _ inf_le_right⟩

theorem natural (i : V ≤ U) (s : Sec M U) :
    D.applyTo (res M i s) = res N i (D.applyTo s) := by
  apply D.test
  intro p W j k
  rw [D.spec _ p W _ k,res_res,res_res,D.spec _ p W _ k]

def toHom : M ⟶ N := ⟨{
  app V := ModuleCat.ofHom {
    toFun := D.applyTo (U := V.unop)
    map_add' s t := by
      apply D.test
      intro p W j k
      rw [res_add,D.spec _ p W _ k,D.spec _ p W _ k,D.spec _ p W _ k,res_add,map_add]
    map_smul' r s := by
      change D.applyTo ((show Ring V.unop from r) • s) = r • D.applyTo s
      apply D.test
      intro p W j k
      rw [res_smul,D.spec _ p W _ k,D.spec _ p W _ k,res_smul,map_smul] }
  naturality i := by
    apply ModuleCat.hom_ext
    apply LinearMap.ext
    exact D.natural i.unop.le }⟩

theorem eval (s : Sec M U) (p : X) (i : U ≤ D.chart p) :
    evalHom D.toHom U s = (D.part p).app U i s := by
  change D.applyTo s = _
  simpa only [res_id] using D.spec s p U le_rfl i

end Cover
end On
end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.On.Cover.toHom
