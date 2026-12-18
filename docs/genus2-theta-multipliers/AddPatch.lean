import AddInfinity

/-! A chart at the image point, valid throughout a neighborhood. -/
namespace ThetaWitness.OrdinaryModel.Cubic.Addition
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v m c z r t N D : k} {P Q : Point a b}
open ThetaSections.Atlas
variable {X I : Type} {S : Patch k X I} {o : X} {f g : X → Point a b} {i j : Bool}
  {F G : X → k}

structure Has (S : Patch k X I) (o : X) (f : X → Point a b) (i : Bool) : Prop where
  src : S.dom o
  dom : ThetaSections.Atlas.Near S o (fun w => onPatch i (f w))
  coords : ∀ l, Frac S o (fun w => entry i l (f w))

def Good (S : Patch k X I) (o : X) (f : X → Point a b) := ∃ i, Has S o f i

theorem Has.view (p : Has S o f i) : ThetaSections.Atlas.Near S o (fun w =>
    View (f w) i (entry i false (f w)) (entry i true (f w))) :=
  p.dom.mono fun _ d => ⟨d,rfl,rfl⟩

theorem Good.atPatch (p : Good S o f) (d : onPatch j (f o)) : Has S o f j := by
  obtain ⟨i,h⟩ := p
  have t := localChange j h.dom h.coords d
  exact ⟨h.src,t.1,t.2⟩

theorem Good.finite (p : Good S o f) (d : f o ≠ .origin) : Has S o f false := by
  apply p.atPatch
  revert d
  cases f o <;> simp [onPatch]

theorem Good.infinity (p : Good S o f) (d : f o = .origin) : Has S o f true :=
  p.atPatch (by rw [d]; exact True.intro)

theorem Good.constant (d : S.dom o) (P : Point a b) : Good S o (fun _ => P) := by
  obtain ⟨i,h⟩ := covers P
  exact ⟨i,d,(neighborhood d).mono fun _ _ => h,fun _ => (ThetaSections.Atlas.Poly.const _).frac d⟩

theorem byView (d : S.dom o) (p : Frac S o F) (q : Frac S o G)
    (h : ThetaSections.Atlas.Near S o (fun w => View (f w) i (F w) (G w))) :
    Good S o f := by
  refine ⟨i,d,h.mono fun _ b => b.1,?_⟩
  rintro (_ | _)
  · exact p.agree (h.mono fun _ b => b.2.1.symm)
  exact q.agree (h.mono fun _ b => b.2.2.symm)

theorem num (d : S.dom o) (t : k) : Frac S o (fun _ => t) :=
  (ThetaSections.Atlas.Poly.const t).frac d

theorem minus (d : S.dom o) (p : Frac S o F) : Frac S o (fun w => -F w) :=
  ((num d (-1)).mul p).agree ((neighborhood d).mono fun _ _ => by grind)

theorem diff (d : S.dom o) (p : Frac S o F) (q : Frac S o G) :
    Frac S o (fun w => F w - G w) :=
  (p.add (minus d q)).agree ((neighborhood d).mono fun _ _ => by grind)

#print axioms Has.view
#print axioms Good.atPatch
#print axioms Good.finite
#print axioms Good.infinity
#print axioms Good.constant
#print axioms byView
#print axioms num
#print axioms minus
#print axioms diff
end
end ThetaWitness.OrdinaryModel.Cubic.Addition
