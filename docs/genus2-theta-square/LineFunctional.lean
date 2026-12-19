import ImageFrame

/-! Any morphism from a divisor line into the structure sheaf acts
by one rational multiplier, regular in the dual line. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology
open ThetaSquare.Sections
variable (x : Patch c) (j : lineModule c x ⟶ trivial (scheme c))

theorem functional_multiplier :
    ∃ r : FF c, ∀ U : (scheme c).Opens, ∀ s : Sections.Sec (lineModule c x) U, ∀ p : U,
      (toRegular c j U s).val p = r * readLine c x U s p := by
  let A : (scheme c).Opens := domainOf c x 1
  let e : Sections.Sec (lineModule c x) A := constantOn c x 1 A le_rfl
  let a : A := ⟨some ⊥,generic c x 1⟩
  refine ⟨(toRegular c j A e).val a,?_⟩
  intro U s p
  let t : moduleSection c x U := s
  let W : (scheme c).Opens := (U ⊓ A) ⊓ domainOf c 0 (t.val p)
  have i : W ≤ U := le_trans inf_le_left inf_le_left
  have l : W ≤ A := le_trans inf_le_left inf_le_right
  let b : W := ⟨some ⊥,⟨U.isOpen.2 ⟨_,p.property⟩,a.property⟩,generic c 0 _⟩
  let r : Sections.Ring W := (unitEquiv c W).symm (constantOn c 0 (t.val p) W inf_le_right)
  have h : res (lineModule c x) i s = r • res (lineModule c x) l e := by
    apply Subtype.ext
    funext q
    change t.val ⟨_,i q.property⟩ = t.val p * 1
    rw [mul_one]
    exact t.property.1 _ _
  have m : res (trivial (scheme c)) i (evalHom j U s) =
      r • res (trivial (scheme c)) l (evalHom j A e) :=
    (res_map i j s).trans ((congrArg (evalHom j W) h).trans
      ((map_smul (evalHom j W) _ _).trans (congrArg (r • ·) (res_map l j e).symm)))
  have v := congrArg (fun f : ringOn (stalkRing c) W => f.val b) m
  change (toRegular c j U s).val ⟨_,i b.property⟩ =
    t.val p * (toRegular c j A e).val ⟨_,l b.property⟩ at v
  rw [(toRegular c j U s).property.1 _ p,(toRegular c j A e).property.1 _ a,mul_comm] at v
  exact v

theorem functional_section :
    ∃ r : FF c, (∀ p, germ c (-x) p r) ∧
      ∀ U : (scheme c).Opens, ∀ s : Sections.Sec (lineModule c x) U, ∀ p : U,
        (toRegular c j U s).val p = r * readLine c x U s p := by
  obtain ⟨r,h⟩ := functional_multiplier c x j
  refine ⟨r,fun p => ?_,h⟩
  obtain ⟨u,g,t⟩ := basisAt c x p
  let A : (scheme c).Opens := domainOf c x u
  let s : Sections.Sec (lineModule c x) A := constantOn c x u A le_rfl
  let q : A := ⟨p,g⟩
  have d := (toRegular c j A s).property.2 q
  rw [h] at d
  have k := product c 0 (-x) p ((structure_test c p (r * u.val)).mp d) t
  rw [zero_add,mul_assoc,Units.mul_inv,mul_one] at k
  exact k

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.functional_section
