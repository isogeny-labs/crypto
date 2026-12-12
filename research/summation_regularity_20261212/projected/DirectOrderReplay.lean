import Lean.Data.Json
import CanonicalHistogram
import ProjectiveBatch

namespace DirectOrderReplay

structure Term where
  powers : List Nat
  coefficient : Int
  deriving Lean.FromJson

structure Input where
  schema : Nat
  modulus : Nat
  domains : List (List Int)
  terms : List Term
  deriving Lean.FromJson

structure Polynomial where
  modulus : Nat
  domains : Array (Array Nat)
  terms : List (Array Nat × Nat)

def swapPowers (i j : Nat) (powers : Array Nat) : Array Nat :=
  powers.swapIfInBounds i j

def verifySwap (coefficients : Std.HashMap (List Nat) Nat) (terms : List (Array Nat × Nat))
    (i j : Nat) : Bool :=
  terms.all fun (powers, coefficient) => coefficients[(swapPowers i j powers).toList]?.getD 0 == coefficient

def indexTerms (modulus arity : Nat) (coefficients : Std.HashMap (List Nat) Nat) :
    List Term → Except String (Std.HashMap (List Nat) Nat)
  | [] => .ok coefficients
  | term :: rest =>
    if term.powers.length ≠ arity then .error "input exponent vector has the wrong arity"
    else if coefficients.contains term.powers then .error "input repeats an exponent vector"
    else
      let value := (term.coefficient % Int.ofNat modulus).toNat
      indexTerms modulus arity (coefficients.insert term.powers value) rest

def indexedTerms (coefficients : Std.HashMap (List Nat) Nat) (terms : List Term) :
    List (Array Nat × Nat) :=
  terms.filterMap fun term =>
    let coefficient := coefficients[term.powers]?.getD 0
    if coefficient == 0 then none else some (term.powers.toArray, coefficient)

/-- Validate the chain partition and its generating swaps on the raw input. -/
def prepare (input : Input) (chains : List (List Nat)) : Except String Polynomial := do
  unless input.schema == 1 do throw "unsupported input schema"
  unless 2 ≤ input.modulus do throw "modulus must be at least two"
  let arity := input.domains.length
  unless arity > 0 do throw "input must contain the final coordinate"
  unless chains.all (! ·.isEmpty) && chains.flatten.mergeSort == List.range (arity - 1) do
    throw "chains must partition the ordinary input coordinates"
  let raw := (input.domains.map (fun base => base.mergeSort.eraseDups)).toArray
  let coefficients ← indexTerms input.modulus arity {} input.terms
  let terms := indexedTerms coefficients input.terms
  for chain in chains do
    for (i, j) in chain.zip chain.tail do
      unless raw[i]! == raw[j]! do throw s!"raw domains differ across chain swap {i}, {j}"
      unless verifySwap coefficients terms i j do
        throw s!"polynomial is not invariant under chain swap {i}, {j}"
  return {
    modulus := input.modulus
    domains := raw.map fun base => (base.map fun x => (x % Int.ofNat input.modulus).toNat).toArray
    terms
  }

/-- Each canonical parent supplies one rank choice and its number of possible next ranks. -/
structure ParentChoice where
  residues : List Nat
  width : Nat
  ranks : List Nat

def choiceFromRanks (domain : Array Nat) (ranks : List Nat) : ParentChoice :=
  {residues := ranks.reverse.map (fun rank => domain[rank]!),
   width := domain.size - ranks.headD 0, ranks := ranks.reverse}

def chainChoices (domain : Array Nat) (assigned : Nat) : List ParentChoice :=
  (CanonicalHistogram.tuples domain.size assigned).map (choiceFromRanks domain)

def widthAt (parents : List ParentChoice) (chain : Nat) : Nat :=
  ((parents[chain]?).map ParentChoice.width).getD 0

structure PreparedTerm where
  coefficient : Nat
  assignedPowers : List Nat
  bucket : List Nat

def termValue (modulus : Nat) (residues : List Nat) (term : PreparedTerm) : Nat :=
  (residues.zip term.assignedPowers).foldl
    (fun acc (x, k) => acc * ProjectiveBatch.powMod modulus x k % modulus) term.coefficient % modulus

def addCoefficient (modulus : Nat) (coefficients : Std.HashMap (List Nat) Nat)
    (bucket : List Nat) (value : Nat) : Std.HashMap (List Nat) Nat :=
  let previous := coefficients[bucket]?.getD 0
  coefficients.insert bucket ((previous + value) % modulus)

def addTerm (modulus : Nat) (residues : List Nat) (coefficients : Std.HashMap (List Nat) Nat)
    (term : PreparedTerm) : Std.HashMap (List Nat) Nat :=
  addCoefficient modulus coefficients term.bucket (termValue modulus residues term)

def coefficientMap (modulus : Nat) (terms : List PreparedTerm) (residues : List Nat) :
    Std.HashMap (List Nat) Nat :=
  terms.foldl (addTerm modulus residues) {}

def supportSize (modulus : Nat) (terms : List PreparedTerm) (residues : List Nat) : Nat :=
  (coefficientMap modulus terms residues).fold (fun n _ c => if c = 0 then n else n + 1) 0

abbrev PowerTable := Std.HashMap (Nat × Nat) Nat

def storePowerEntry (entry : (Nat × Nat) → α) (limit : Nat)
    (table : Std.HashMap (Nat × Nat) α) (key : Nat × Nat) : Std.HashMap (Nat × Nat) α :=
  if table.size < limit && !table.contains key then
    table.insert key (entry key)
  else table

def storePower (modulus limit : Nat) (table : PowerTable) (key : Nat × Nat) : PowerTable :=
  storePowerEntry (fun (residue, exponent) => ProjectiveBatch.powMod modulus residue exponent) limit table key

/-- Traverse the same bounded set of keys for a preload plan or a table of evaluated powers. -/
def buildPowerEntries (poly : Polynomial) (axes : List Nat) (limit : Nat)
    (entry : (Nat × Nat) → α) : Std.HashMap (Nat × Nat) α :=
  if limit == 0 || poly.domains.any (·.isEmpty) then {}
  else axes.foldl (fun table axis =>
    poly.domains[axis]!.foldl (fun table residue =>
      poly.terms.foldl (fun table (powers, _) =>
        storePowerEntry entry limit table (residue, powers[axis]!)) table) table) {}

def buildPowerTable (poly : Polynomial) (axes : List Nat) (limit : Nat) : PowerTable :=
  buildPowerEntries poly axes limit (fun (residue, exponent) => ProjectiveBatch.powMod poly.modulus residue exponent)

structure PowerUse where
  evaluations : Nat := 0
  hits : Nat := 0

def PowerUse.add (a b : PowerUse) : PowerUse :=
  ⟨a.evaluations + b.evaluations, a.hits + b.hits⟩

def cachedPower (modulus : Nat) (table : PowerTable) (key : Nat × Nat) : Nat × PowerUse :=
  match table[key]? with
  | some value => (value, {hits := 1})
  | none => (ProjectiveBatch.powMod modulus key.1 key.2, {evaluations := 1})

def cachedTerm (modulus : Nat) (table : PowerTable) (residues : List Nat)
    (term : PreparedTerm) : Nat × PowerUse :=
  let (value, used) := (residues.zip term.assignedPowers).foldl (fun (acc, used) key =>
    let (power, use) := cachedPower modulus table key
    (acc * power % modulus, used.add use)) (term.coefficient, {})
  (value % modulus, used)

def cachedCoefficients (modulus : Nat) (table : PowerTable) (terms : List PreparedTerm)
    (residues : List Nat) : Std.HashMap (List Nat) Nat × PowerUse :=
  terms.foldl (fun (coefficients, used) term =>
    let (value, use) := cachedTerm modulus table residues term
    (addCoefficient modulus coefficients term.bucket value, used.add use)) ({}, {})

def evalSupport (modulus : Nat) (cache : Option PowerTable) (terms : List PreparedTerm)
    (residues : List Nat) : Nat × PowerUse :=
  match cache with
  | none => (supportSize modulus terms residues, {})
  | some table =>
    let (coefficients, used) := cachedCoefficients modulus table terms residues
    (coefficients.fold (fun n _ c => if c = 0 then n else n + 1) 0, used)

structure Work where
  parents : Nat := 0
  children : Nat := 0
  termVisits : Nat := 0
  powerEvaluations : Nat := 0
  powerCacheHits : Nat := 0
  maxPowerEntries : Nat := 0
  deriving Lean.ToJson

def Work.add (a b : Work) : Work :=
  ⟨a.parents + b.parents, a.children + b.children, a.termVisits + b.termVisits,
    a.powerEvaluations + b.powerEvaluations, a.powerCacheHits + b.powerCacheHits,
    max a.maxPowerEntries b.maxPowerEntries⟩

structure RowResult where
  weights : List Nat
  parents : Nat
  children : Nat
  used : PowerUse := {}

def visit (modulus : Nat) (cache : Option PowerTable) (terms : List PreparedTerm) (edges : List Nat)
    (prior : List ParentChoice) (result : RowResult) :
    List (List ParentChoice) → RowResult
  | [] =>
      let parents := prior.reverse
      let (support, use) := evalSupport modulus cache terms (parents.flatMap ParentChoice.residues)
      let childVisits := edges.map (widthAt parents)
      { weights := List.zipWith (fun weight width => weight + support * width) result.weights childVisits,
        parents := result.parents + 1, children := result.children + childVisits.sum,
        used := result.used.add use }
  | chain :: rest => chain.foldl (fun acc parent =>
      visit modulus cache terms edges (parent :: prior) acc rest) result

def projectTerms (poly : Polynomial) (assigned remaining : List Nat) : List PreparedTerm :=
  poly.terms.map fun (powers, coefficient) =>
    { coefficient, assignedPowers := assigned.map (fun i => powers[i]!),
      bucket := remaining.map (fun i => powers[i]!) }

/-- Re-evaluate every term at every canonical parent. The remaining exponents index buckets. -/
def replayRow (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (cache : Option PowerTable := none) :
    List Nat × Work :=
  if edges.isEmpty || poly.domains.any (·.isEmpty) then (edges.map (fun _ => 0), {})
  else
    let slices := chains.zip counts
    let assigned := slices.flatMap (fun (chain, n) => chain.take n)
    let remaining := (slices.flatMap (fun (chain, n) => chain.drop n)) ++ [poly.domains.size - 1]
    let terms := projectTerms poly assigned remaining
    let choices := slices.map fun (chain, n) => chainChoices poly.domains[chain.headD 0]! n
    let result := visit poly.modulus cache terms edges []
      { weights := edges.map (fun _ => 0), parents := 0, children := 0 } choices
    let termVisits := result.parents * terms.length
    let evaluations := if cache.isSome then result.used.evaluations else termVisits * assigned.length
    let work : Work := {
      parents := result.parents
      children := result.children
      termVisits := termVisits
      powerEvaluations := evaluations
      powerCacheHits := result.used.hits }
    (result.weights, work)

end DirectOrderReplay
