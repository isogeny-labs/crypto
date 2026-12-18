import FramePowers

/-! Enumerate each product fiber by two translated seven-point lists. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

def rowIndex (i : Fin 2401) : Fin 49 := ⟨i.val / 49,by omega⟩
def colIndex (i : Fin 2401) : Fin 49 := ⟨i.val % 49,by omega⟩

omit [IsCharP k FrobField.primeSize] in
theorem axesIndex (F : Fin 49 → Points h) (inj : Function.Injective F)
    (z : Axes (Points h)) :
    Function.Injective (fun i => z + (⟨F (rowIndex i),F (colIndex i)⟩ : Axes (Points h))) := by
  intro i j e
  have g : (⟨F (rowIndex i),F (colIndex i)⟩ : Axes (Points h)) =
      ⟨F (rowIndex j),F (colIndex j)⟩ := by grind
  have r : rowIndex i = rowIndex j := inj (congrArg Axes.x g)
  have c : colIndex i = colIndex j := inj (congrArg Axes.y g)
  have l := congrArg Fin.val r
  have u := congrArg Fin.val c
  simp only [rowIndex,colIndex] at l u
  omega

include H
theorem grid (y : Axes (Points h)) :
    ∃ g : Fin 2401 → Axes (Points h), Function.Injective g ∧
      (∀ i, (7:Int) • g i = y) ∧ ∀ x, (7:Int) • x = y → ∃ i, g i = x := by
  obtain ⟨z,rfl⟩ := divideAxes h H y
  obtain ⟨f,inj,all,_⟩ := labels h H
  let F := fun i => (f i).val
  let t := fun i => (⟨F (rowIndex i),F (colIndex i)⟩ : Axes (Points h))
  refine ⟨fun i => z + t i,axesIndex h F (fun _ _ e => inj (Subtype.ext e)) z,?_,?_⟩
  · intro i
    have k : (7:Int) • t i = 0 := Axes.ext (f _).property (f _).property
    rw [IntModule.zsmul_add,k,AddCommMonoid.add_zero]
  intro x e
  let w := x-z
  have zero : (7:Int) • w = 0 := by
    unfold w
    rw [AddCommGroup.sub_eq_add_neg,IntModule.zsmul_add,IntModule.zsmul_neg,e]
    grind
  obtain ⟨i,l⟩ := all ⟨w.x,congrArg Axes.x zero⟩
  obtain ⟨j,r⟩ := all ⟨w.y,congrArg Axes.y zero⟩
  let m : Fin 2401 := ⟨49*i.val+j.val,by omega⟩
  have a : rowIndex m = i := by apply Fin.ext; simp only [rowIndex,m]; omega
  have b : colIndex m = j := by apply Fin.ext; simp only [colIndex,m]; omega
  have eq : t m = w := by
    unfold t; rw [a,b]
    exact Axes.ext (congrArg Subtype.val l) (congrArg Subtype.val r)
  exact ⟨m,by change z + t m = x; rw [eq]; unfold w; grind⟩

omit H [IsCharP k FrobField.primeSize] in
theorem sepLinear {n : Nat} (H : Closed k) (u v : Fin n → k)
    (inj : ∀ i j, u i = u j → v i = v j → i = j) :
    ∃ c : k, Function.Injective (fun i => u i + c*v i) := by
  let bad := fun i j => (u j-u i)*(v i-v j)⁻¹
  obtain ⟨c,l⟩ := H.fresh ((List.finRange n).flatMap fun i => (List.finRange n).map (bad i))
  refine ⟨c,?_⟩
  intro i j e
  change u i + c*v i = u j + c*v j at e
  by_cases t : v i = v j
  · exact inj i j (by grind) t
  have r := Field.mul_inv_cancel (show v i-v j ≠ 0 by grind)
  have b : bad i j = c := by unfold bad; grind
  exact (l (List.mem_flatMap.mpr ⟨i,by simp,List.mem_map.mpr ⟨j,by simp,b⟩⟩)).elim

#print axioms axesIndex
#print axioms grid
#print axioms sepLinear
end
end ThetaWitness.OrdinaryModel.Example.Geometric
