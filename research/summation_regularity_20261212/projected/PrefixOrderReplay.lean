import DirectOrderReplay

namespace PrefixOrderReplay

open DirectOrderReplay

abbrev Entry := List Nat × Nat
abbrev Coefficients := Std.HashMap (List Nat) Nat
abbrev Assignment := List (Nat × Nat)

/-- The assigned exponent is replaced by zero to retain the original axis indexing. -/
def projectEntry (modulus axis power : Nat) (entry : Entry) : Entry :=
  (entry.1.set axis 0, entry.2 * power % modulus)

def specializeEntry (modulus axis residue : Nat) (entry : Entry) : Entry :=
  projectEntry modulus axis (ProjectiveBatch.powMod modulus residue entry.1[axis]!) entry

def addPrefixCoefficient (modulus : Nat) (prune : Bool) (map : Coefficients)
    (key : List Nat) (value : Nat) : Coefficients :=
  let next := (map[key]?.getD 0 + value) % modulus
  if prune && next == 0 then map.erase key else map.insert key next

def mergeRows (modulus : Nat) (rows : List Entry) (prune : Bool := false) : Coefficients :=
  rows.foldl (fun out (key, value) => addPrefixCoefficient modulus prune out key value) {}

/-- Specialize the previously merged coefficients at the next axis. -/
def specializeMap (modulus axis residue : Nat) (input : Coefficients) (prune : Bool := false) :
    Coefficients :=
  mergeRows modulus (input.toList.map (specializeEntry modulus axis residue)) prune

def coordinate (poly : Polynomial) (choice : Nat × Nat) : Nat :=
  poly.domains[choice.1]![choice.2]!

def directRows (poly : Polynomial) (assignment : Assignment) : List Entry :=
  poly.terms.map fun (powers, coefficient) =>
    assignment.foldl (fun entry choice =>
      specializeEntry poly.modulus choice.1 (coordinate poly choice) entry)
      (powers.toList, coefficient)

def directMap (poly : Polynomial) (assignment : Assignment) (prune : Bool := false) : Coefficients :=
  mergeRows poly.modulus (directRows poly assignment) prune

def evaluateEntry (modulus axis residue : Nat) (powers : Option PowerTable) (entry : Entry) :
    Entry × PowerUse :=
  let key := (residue, entry.1[axis]!)
  let (power, used) := match powers with
    | some table => cachedPower modulus table key
    | none => (ProjectiveBatch.powMod modulus key.1 key.2, {evaluations := 1})
  (projectEntry modulus axis power entry, used)

def mergeEvaluated (modulus : Nat) (prune : Bool) (items : List α)
    (evaluate : α → Entry × PowerUse) : Coefficients × PowerUse :=
  items.foldl (fun (map, used) item =>
    let (entry, use) := evaluate item
    (addPrefixCoefficient modulus prune map entry.1 entry.2, used.add use)) ({}, {})

def specializeMapWith (modulus axis residue : Nat) (input : Coefficients) (prune : Bool)
    (powers : Option PowerTable) : Coefficients × PowerUse :=
  mergeEvaluated modulus prune input.toList (evaluateEntry modulus axis residue powers)

def evaluateAssignment (poly : Polynomial) (assignment : Assignment) (powers : Option PowerTable)
    (entry : Entry) : Entry × PowerUse :=
  assignment.foldl (fun (current, used) choice =>
    let (next, use) := evaluateEntry poly.modulus choice.1 (coordinate poly choice) powers current
    (next, used.add use)) (entry, {})

def directMapWith (poly : Polynomial) (assignment : Assignment) (prune : Bool)
    (powers : Option PowerTable) : Coefficients × PowerUse :=
  mergeEvaluated poly.modulus prune poly.terms (fun (exponents, coefficient) =>
    evaluateAssignment poly assignment powers (exponents.toList, coefficient))

def surviving (map : Coefficients) : Nat :=
  map.fold (fun n _ c => if c == 0 then n else n + 1) 0

structure Cache where
  maps : Std.HashMap Assignment Coefficients := {}
  slots : Nat := 0
  entries : Nat := 0

/-- Charge one slot per stored prefix in addition to its coefficient entries. -/
def remember (limit : Nat) (cache : Cache) (key : Assignment) (map : Coefficients) : Cache :=
  let charge := map.size + 1
  if cache.maps.contains key || cache.slots + charge > limit then cache
  else ⟨cache.maps.insert key map, cache.slots + charge, cache.entries + map.size⟩

structure Work where
  parents : Nat := 0
  children : Nat := 0
  coefficientVisits : Nat := 0
  powerEvaluations : Nat := 0
  powerCacheHits : Nat := 0
  prefixHits : Nat := 0
  directFallbacks : Nat := 0
  deriving Lean.ToJson

def Work.add (a b : Work) : Work :=
  ⟨a.parents + b.parents, a.children + b.children, a.coefficientVisits + b.coefficientVisits,
    a.powerEvaluations + b.powerEvaluations, a.powerCacheHits + b.powerCacheHits, a.prefixHits + b.prefixHits,
    a.directFallbacks + b.directFallbacks⟩

def resolve (poly : Polynomial) (cache : Cache) (assignment : Assignment) (prune : Bool)
    (powers : Option PowerTable := none) :
    Coefficients × Work :=
  match assignment.getLast?, cache.maps[assignment.dropLast]? with
  | some choice, some prior =>
    let (map, used) := specializeMapWith poly.modulus choice.1 (coordinate poly choice) prior prune powers
    (map, {
      coefficientVisits := prior.size
      powerEvaluations := used.evaluations
      powerCacheHits := used.hits
      prefixHits := 1 })
  | _, _ =>
    let (map, used) := directMapWith poly assignment prune powers
    (map, {
      coefficientVisits := poly.terms.length
      powerEvaluations := used.evaluations
      powerCacheHits := used.hits
      directFallbacks := if assignment.isEmpty then 0 else 1 })

structure RowResult where
  weights : List Nat
  cache : Cache
  work : Work := {}

def visit (poly : Polynomial) (limit : Nat) (prune : Bool) (powers : Option PowerTable)
    (edges : List Nat) (assignedAxes : List Nat)
    (prior : List ParentChoice) (result : RowResult) : List (List ParentChoice) → RowResult
  | [] =>
    let parents := prior.reverse
    let assignment := assignedAxes.zip (parents.flatMap ParentChoice.ranks)
    let (map, work) := resolve poly result.cache assignment prune powers
    let support := surviving map
    let childVisits := edges.map (widthAt parents)
    let cache := remember limit result.cache assignment map
    { weights := List.zipWith (fun weight width => weight + support * width) result.weights childVisits,
      cache, work := (result.work.add work).add {parents := 1, children := childVisits.sum} }
  | choices :: rest => choices.foldl (fun acc parent =>
      visit poly limit prune powers edges assignedAxes (parent :: prior) acc rest) result

def replayRow (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (limit : Nat) (cache : Cache) (prune : Bool := true) (powers : Option PowerTable := none) : RowResult :=
  let initial : RowResult := {weights := edges.map (fun _ => 0), cache}
  if edges.isEmpty || poly.domains.any (·.isEmpty) then initial
  else
    let slices := chains.zip counts
    let assigned := slices.flatMap (fun (chain, n) => chain.take n)
    let choices := slices.map fun (chain, n) => chainChoices poly.domains[chain.headD 0]! n
    visit poly limit prune powers edges assigned [] initial choices

end PrefixOrderReplay
