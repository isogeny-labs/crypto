import RelativeForms

/-! The representing sheaf is unique, preserving the universal derivation. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
variable {K : Type} [Field K] {k : K →+* Ring (⊤ : X.Opens)}

theorem RelativeD.unique {d : RelativeD k M} {e : RelativeD k N}
    (u : d.Universal) (v : e.Universal) :
    ∃! f : M ≅ N, ∀ U r, evalHom f.hom U (d.app U r) = e.app U r := by
  obtain ⟨f,h,j⟩ := u N e
  obtain ⟨g,a,_⟩ := v M d
  have l : f ≫ g = 𝟙 M := by
    apply (u M d).unique
    · intro V r
      change evalHom g V (evalHom f V (d.app V r)) = _
      rw [h,a]
    · exact fun _ _ => rfl
  have m : g ≫ f = 𝟙 N := by
    apply (v N e).unique
    · intro V r
      change evalHom f V (evalHom g V (e.app V r)) = _
      rw [a,h]
    · exact fun _ _ => rfl
  exact ⟨⟨f,g,l,m⟩,h,fun _ w => Iso.ext (j _ w)⟩

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.RelativeD.unique
