import Lake
open Lake DSL

-- Standalone check of `TheoremOfTheSquare.lean` (theorem of the square for
-- the Jacobian of a smooth plane cubic). Mathlib is pinned to the same
-- revision as `~/work/crypto-lean` so the prebuilt olean cache there is
-- reused; see `lake-manifest.json`.
package TheoremOfTheSquare where
  srcDir := "."

require mathlib from git
  "https://github.com/leanprover-community/mathlib4" @ "cfc55fc58714a59dc06e6e79edc6d1d95140d3c2"

@[default_target]
lean_lib TheoremOfTheSquare where
  srcDir := "."
  globs := #[`TheoremOfTheSquare]