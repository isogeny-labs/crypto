import LineIso

/-! Compare local frames on a neighborhood of each center. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable {F G : Frames (curve (a:=a) (b:=b))}

theorem sameNear (H : Closed k) (c : ∀ P, F.scale P P = G.scale P P)
    (e : ∀ P, Often (fun Q => F.scale P Q = G.scale P Q)) : cls F = cls G := by
  apply same.mpr
  refine ⟨fun _ => 1,fun _ => Ne.symm Field.zero_ne_one,fun P => ?_⟩
  have d := shrink H (e P) (c P)
  constructor
  · apply ((Atlas.Poly.const 1).frac (here P)).agree
    exact d.mono fun Q u => by rw [Semiring.one_mul,← u,Field.mul_inv_cancel (F.nz P Q)]
  dsimp only
  rw [Semiring.one_mul,← c,Field.mul_inv_cancel (F.nz P P)]
  exact Ne.symm Field.zero_ne_one

theorem realizeZero (H : Closed k) :
    realize H (abel (.origin : Point a b)) = neutral here := by
  change cls (line H (.single .origin)) = cls (flat here)
  refine sameNear H (fun P => weightSelf _ _) (fun P => oftenAll fun Q => ?_)
  exact weightOff _ (by rw [DivZero.coeffSingle,basedOrigin]) Q

theorem realizeAdd (H : Closed k) (u v : PicZero a b) :
    realize H (picAdd u v) = times (realize H u) (realize H v) := by
  induction u using Quotient.ind with
  | _ D =>
    induction v using Quotient.ind with
    | _ E =>
      change cls (line H (D.join E)) = cls (tensor (line H D) (line H E))
      apply sameNear H
      · intro P; simp only [line,tensor,weightSelf,Semiring.mul_one]
      intro P
      apply Generic.mono (Generic.and (weightGeneric (D.join E) P)
        (((weightGeneric D P).and (weightGeneric E P)).and (paramLive P)))
      intro x y _ t
      dsimp only [line,tensor]
      rw [t.1,t.2.1.1,t.2.1.2,DivZero.coeffJoin,show -(D.coeff P+E.coeff P) =
        -D.coeff P + -E.coeff P by omega,Field.zpow_add t.2.2]

theorem curveId : Map (curve (a:=a) (b:=b)) curve id := Map.self here

open ThetaWitness.OrdinaryModel.FrobField (primeSize)
variable {a' b' : k} [IsCharP k primeSize] (ha : a^primeSize = a') (hb : b^primeSize = b')
include ha hb

theorem relativeMap : Map (curve (a:=a) (b:=b)) curve (relative a' b') := by
  intro P
  have e : side (relative a' b' P) = side P := by
    cases P with
    | origin => rfl
    | aff x y t => rw [relativeAff ha hb t]; rfl
  refine ⟨here P,(neighborhood (here P)).mono ?_,?_⟩
  · intro Q d
    change onPatch (side (relative a' b' P)) (relative a' b' Q)
    rw [e]; exact (patchPower ha hb _ _).mpr d
  intro j
  apply (((Atlas.Poly.var j).frac (here P)).pow primeSize).agree
  apply (neighborhood (here P)).mono
  intro Q d
  change (entry (side P) j Q)^primeSize = entry (side (relative a' b' P)) j (relative a' b' Q)
  rw [e,entryPower ha hb _ _ Q d]

#print axioms sameNear
#print axioms realizeZero
#print axioms realizeAdd
#print axioms curveId
#print axioms relativeMap
end
end ThetaSections.Line
