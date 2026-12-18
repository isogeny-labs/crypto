import LineRelative

/-! The product atlas and the two closed axes, in the coordinates of
    the actual equations. The second inclusion is regular in transported
    coordinates. We never assert regularity of inverse Frobenius. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (Map side)
def productAt (z : Axes (Points h)) := patches h (side z.x,side (across h z.y))
def readX (h : FieldData k) (z : Axes (Points h)) := z.x
def readY (z : Axes (Points h)) := across h z.y
def insertX (h : FieldData k) (P : Points h) : Axes (Points h) := ⟨P,0⟩
def insertY (h : FieldData k) (H : Closed k) (P : Other h) : Axes (Points h) :=
  ⟨0,Cubic.pre H (a:=h.read curve.A) (b:=h.read curve.B) rfl rfl P⟩

omit [IsCharP k FrobField.primeSize] in
theorem productHere (z : Axes (Points h)) : (productAt h z).dom z :=
  ⟨Line.here _,Line.here _⟩

omit [IsCharP k FrobField.primeSize] in
theorem mapX : Map (productAt h) Line.curve (readX h) :=
  fun z => ⟨productHere h z,(Atlas.neighborhood (productHere h z)).mono fun _ d => d.1,
    fun j => (Atlas.Poly.var (false,j)).frac (productHere h z)⟩

omit [IsCharP k FrobField.primeSize] in
theorem mapY : Map (productAt h) Line.curve (readY h) :=
  fun z => ⟨productHere h z,(Atlas.neighborhood (productHere h z)).mono fun _ d => d.2,
    fun j => (Atlas.Poly.var (true,j)).frac (productHere h z)⟩

theorem readInsert (P : Other h) : readY h (insertY h H P) = P :=
  (relativeOnto rfl rfl H P).choose_spec

omit [IsCharP k FrobField.primeSize] in
theorem incX : Map Line.curve (productAt h) (insertX h) := by
  intro P
  refine ⟨Line.here P,(Atlas.neighborhood (Line.here P)).mono
    (fun _ d => ⟨d,True.intro⟩),?_⟩
  rintro ⟨_ | _,j⟩
  · exact (Atlas.Poly.var j).frac (Line.here P)
  exact (Atlas.Poly.const 0).frac (Line.here P)

theorem incY : Map Line.curve (productAt h) (insertY h H) := by
  intro P
  refine ⟨Line.here P,(Atlas.neighborhood (Line.here P)).mono ?_,?_⟩
  · intro Q d
    refine ⟨True.intro,?_⟩
    change onPatch (side (readY h (insertY h H P))) (readY h (insertY h H Q))
    rw [readInsert,readInsert]
    exact d
  rintro ⟨_ | _,j⟩
  · exact (Atlas.Poly.const 0).frac (Line.here P)
  apply ((Atlas.Poly.var j).frac (Line.here P)).agree
  apply (Atlas.neighborhood (Line.here P)).mono
  intro Q _
  change entry (side P) j Q =
    entry (side (readY h (insertY h H P))) j (readY h (insertY h H Q))
  rw [readInsert,readInsert]

omit [IsCharP k FrobField.primeSize] in
theorem localMap {u : Axes (Points h) → Axes (Points h)}
    (e : Regular (productSpace h) (productSpace h) u) : Map (productAt h) (productAt h) u :=
  fun z => Atlas.locate (compatible h) e z _ _ (productHere h z) (productHere h (u z))

omit [IsCharP k FrobField.primeSize] in
theorem pullEq {X Y I J : Type} {C : X → Atlas.Patch k X I} {D : Y → Atlas.Patch k Y J}
    {u v : X → Y} (m : Map C D u) (n : Map C D v) (e : ∀ z, u z = v z)
    (L : Line.Pic D) : Line.back m L = Line.back n L := by
  have := funext e
  subst v
  rfl

#print axioms productHere
#print axioms mapX
#print axioms mapY
#print axioms readInsert
#print axioms incX
#print axioms incY
#print axioms localMap
#print axioms pullEq
end
end ThetaWitness.OrdinaryModel.Example.Geometric
