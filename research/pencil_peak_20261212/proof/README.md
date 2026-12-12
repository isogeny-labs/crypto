# Localizing evidence in a transcript

Use Lean 4.34.1 and bundled Std only. Run the repository gate
`tools/lean/proof-gate.sh research/pencil_peak_20261212/proof/Blocks.lean`.
From this directory replay with

```sh
dest=$(mktemp -d)
lean -o "$dest/Blocks.olean" Blocks.lean
LEAN_PATH="$dest" leanchecker --fresh -v Blocks
```

See [checks](checks.txt) for the digest, gate, version, axiom audit and replay.

## Interface to §9

Fix the coins and installation. A Tape is a length-p word and
pool lists all such words once. State is the accessible state
augmented with the block number. The transition runs one block,
returning none for an early departure. The argument ts fixes
the entire sequence of output states. The predicate miss tests
absence of one specified coupon in a word.

- `Blocks.first` factors the number of compatible sequences
  into the size of a one-step cell and the compatible suffix count.
  The enumeration starts with all words in every block.
- `Blocks.miss_bound` says that if every prescribed transition
  has at least one miss per den words proportionally, the full
  compatible count is at most den to the number of blocks times
  the count missing on every block.
- `Blocks.localize` gives the contrapositive with a witness
  transition. Use den = 100. Empty and impossible transcripts
  cannot satisfy its strict hypothesis.

This is finite counting with multiplicity. Uniform independent
input words give the probability interpretation by division on
positive cells. The streaming reduction, concentration, charge
for a hidden suffix, space and cost bounds are written arguments.
