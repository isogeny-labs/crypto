import ProductMaps

/-! The product uses independent charts and all polynomials in both sets of variables. -/
namespace ThetaSections.Atlas
open Lean.Grind
variable {k X Y Z I J T R G L : Type} [Field k]
  {C : J → Patch k X I} {D : R → Patch k Y T} {E : L → Patch k Z G}

def combine (c : Patch k X I) (d : Patch k Y T) : Patch k (X × Y) (Sum I T) where
  dom z := c.dom z.1 ∧ d.dom z.2
  coord i z := match i with
    | .inl j => c.coord j z.1
    | .inr j => d.coord j z.2

def prod (C : J → Patch k X I) (D : R → Patch k Y T) (i : J × R) :=
  combine (C i.1) (D i.2)

variable {c : Patch k X I} {d : Patch k Y T} {e : Patch k Z G}

theorem LocalMap.thenMap {x : X} {f : X → Y} {g : Y → Z}
    (p : LocalMap c x d f) (q : LocalMap d (f x) e g) : LocalMap c x e (g ∘ f) :=
  ⟨p.source,p.near q.dom,fun i => p.frac (q.coord i)⟩

theorem LocalMap.pair {x : X} {f : X → Y} {g : X → Z}
    (p : LocalMap c x d f) (q : LocalMap c x e g) :
    LocalMap c x (combine d e) (fun w => (f w,g w)) where
  source := p.source
  dom := p.dom.both q.dom
  coord i := by cases i with
    | inl j => exact p.coord j
    | inr j => exact q.coord j

theorem fst {z : X × Y} (h : (combine c d).dom z) :
    LocalMap (combine c d) z c Prod.fst :=
  ⟨h,(neighborhood h).mono fun _ a => a.1,fun i => (Poly.var (c:=combine c d) (.inl i)).frac h⟩

theorem snd {z : X × Y} (h : (combine c d).dom z) :
    LocalMap (combine c d) z d Prod.snd :=
  ⟨h,(neighborhood h).mono fun _ a => a.2,fun i => (Poly.var (c:=combine c d) (.inr i)).frac h⟩

theorem Compatible.prodSpace (a : Compatible C) (b : Compatible D) :
    Compatible (prod C D) where
  cover z := by
    obtain ⟨i,p⟩ := a.cover z.1
    obtain ⟨j,q⟩ := b.cover z.2
    exact ⟨(i,j),p,q⟩
  change z i j s t :=
    ((fst s).thenMap (a.change _ _ _ s.1 t.1)).pair
      ((snd s).thenMap (b.change _ _ _ s.2 t.2))

theorem first (b : Compatible D) : Regular (space (prod C D)) (space C) Prod.fst := by
  apply certify
  intro z i h
  obtain ⟨j,t⟩ := b.cover z.2
  exact ⟨(i,j),fst ⟨h,t⟩⟩

theorem second (a : Compatible C) : Regular (space (prod C D)) (space D) Prod.snd := by
  apply certify
  intro z i h
  obtain ⟨j,t⟩ := a.cover z.1
  exact ⟨(j,i),snd ⟨t,h⟩⟩

theorem pairing (a : Compatible C) {f : X → Y} {g : X → Z}
    (p : Regular (space C) (space D) f) (q : Regular (space C) (space E) g) :
    Regular (space C) (space (prod D E)) (fun z => (f z,g z)) := by
  apply certify
  intro z j t
  obtain ⟨i,s⟩ := a.cover z
  exact ⟨i,(locate a p z i j.1 s t.1).pair (locate a q z i j.2 s t.2)⟩

#print axioms LocalMap.thenMap
#print axioms LocalMap.pair
#print axioms fst
#print axioms snd
#print axioms Compatible.prodSpace
#print axioms first
#print axioms second
#print axioms pairing
end ThetaSections.Atlas
