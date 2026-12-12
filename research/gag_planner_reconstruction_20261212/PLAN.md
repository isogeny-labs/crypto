# GAG planner reconstruction — design and source set

Date: 2026-12-12. Status: plan, not yet implemented. `[pcc:unverified]`

## Why this exists

The frozen GAG protocol (`research/prime_gag_split_graph_protocol_20261211/PROTOCOL.md`,
PR #7822) needs a presentation planner. The protocol records the access
blocker: the planner implementation lives in the vault-locked sibling study
(`crypto-autoresearcher:research/gag_presentation_matched_20261031`, absent
from this host) and in `src/crypto_autoresearcher/index_calculus/diagram.py`
(VLT1 ciphertext on this host; vault locked, no KEY). The protocol authorizes
the alternative path: "reconstruct the planner from the primary source". This
document is that reconstruction's design, with the KB source set that
informs it.

## Sources checked (KB)

research-kb rev d47bbc48 (refresh 2026-11-20; `hybrid_current=false`, lexical
search only). Queries run: "Gao Shaikh Kissinger Holant contraction planner",
"GAG presentation planning tensor network ECDLP", "holant problem tractability
Block Orthogonality Mal'tsev Type Partition", "Graphical Algebraic Geometry
equational calculus Semaev point decomposition diagram", "KN-LIT-c9e59d
graphical algebraic geometry", "Gao Kissinger tensor network contraction
complexity", "Semaev summation polynomial diagram rewrite contraction
resultant". The protocol's own freeze-time queries returned 0 hits (the lead
and sibling are VLT1 vault ciphertext, not indexed as text); the queries above
found the indexed internal notes:

- `source:7957bdffd5730cca471c3b5cc8d42003` — `LEAD-ICE-gag-contraction-planner`
  (crypto-autoresearcher `knowledge/leads/ecdlp/ic-engine/`, commit
  504a02a599dc): the GAG calculus reading (every presentation of a
  point-decomposition system is a sound rewrite of one diagram of S_3 boxes;
  the chained system keeps all m-2 internal wires, S_{m+1} contracts them all
  by resultants, merge trees rewire them, a table of tails evaluates one
  sub-diagram as its finite rational locus) and the measured question (does
  the solver's actual cost depend on the presentation; which side of the
  chained-vs-contracted trade it lands on outside characteristic 2). Its
  next_action names the msolve engine's topology option (chain | tree |
  monolithic, `diagram.py`) and the matched-presentation measurement plan.
- `source:5f1e8c9958e34f20240d7b93da46d1ac` — `KN-LIT-c9e59d`, "Graphical
  Algebraic Geometry: From Ideals and Varieties to Quantum Calculi" (arXiv,
  v1 2026-05-13, read in full 2026-11-01): GCA_k generators (copy, add,
  scale, multiply + units), sound+complete for structured cospans of finitely
  generated commutative k-algebras (Thm 5.18); GAG_q adds the
  finite-field Nullstellensatz rule `qred`, sound+complete for spans of
  F_q-rational loci (Thm 6.10); composing spans along a wire is a pullback =
  wire elimination; closed GAG_q diagram = #CSP with polynomial constraints
  over F_q, rewrite-equivalence #P-hard (Thm 7.2); the paper gives NO new
  solving algorithm — cost stays in the normal-form (Gröbner) step.
- `source:84c3b19320482d9d1f80927f3e2edb39` — `KN-TECH-013`, "Tensor-network /
  tensor-train contraction for counting and solving": the structured system as
  a tensor network (indices = variables, tensors = local constraints, bonds =
  eliminated variables); contraction cost exponential in treewidth
  (Markov-Shi); rank truncation as the second lever (Oseledets; conditional
  contraction, Kourtis). The recursive Semaev definition
  S_m = Res_y(S_k, S_{m-k+2}) is a TREE tensor network whose bonds are the
  eliminated variables; exact contraction = the dense composed-resultant cost
  (measured ~1.979 exponent); rank-chi contraction wins iff the bond rank chi
  needed for recall >= 0.99 grows with exponent < 1 in d = 2^{m-2}
  (bond rank, not degree, is the invariant — KN-OPEN-007).
- `source:292a4a43a6b9a268efa5131d2ce21443` — the 2026-11-01 session log
  (the GAG atlas rows, the Cai-Chen correction: semantic completeness is not
  a complexity lower bound; the tractability test is the three-condition
  Block Orthogonality / Mal'tsev / Type Partition dichotomy; the Springer
  acquisition gate).
- The frozen protocol itself and the split-graph study
  (`research/prime_split_graph_triangular_20261210/`, merged PR #7713:
  fixtures under ladder seed 315, F83/F101/F127 at graph degrees 3/4/5,
  nine systems.json, 14,040 systems; the raw tree is regenerable per
  RUN-RECEIPT.md).

## What a "presentation" is here

A presentation of a split-graph (secant) system is a sound rewrite of the
same decomposition predicate in the GAG_q calculus: the same solution set
over F_p, reached through a different organization of the same information —
which internal wires are contracted (resultants / elimination), which are
kept as unknowns, which sub-diagrams are evaluated as finite relations
(tables of tails). The three named topologies from the atlas lead:

- **monolithic**: contract everything at once (the incumbent: the dense
  composed resultant / the triangular extractor on the full system);
- **chain**: keep the m-2 internal wires, eliminate one at a time in a
  chained order (the S_m recursion shape);
- **tree**: a merge-tree rewiring — eliminate along a tree decomposition,
  contracting sibling subtrees (the low-treewidth shape; cost exponential
  in the width, per Markov-Shi).

The planner's job: from the public structural data of a `systems.json`
system (curve, target, factor base, graph, polynomials — never the secret
fields, per the protocol's forbidden-input list), choose a topology (and,
for the tree arm, a decomposition) and construct the presented system.

## Reconstruction design

1. **Fixture layer**: regenerate the nine systems.json (ladder seed 315,
   RUN-RECEIPT.md commands, hashes pinned there). The planner reads only
   public fields; a digest of the planner input excludes every secret field
   and a mutation control plants a secret and must change the digest
   (protocol "No secrets").
2. **Presentation representation**: a presentation is recorded as
   (elimination order / variable grouping, contraction schedule, the
   presented polynomial system's variables and equations). The construction
   must be exact in F_p — every presented system is a concrete polynomial
   system, not an abstract diagram; the GAG calculus guarantees the rewrite
   is sound (same F_q-rational locus), and the semantic bridge below
   checks it per cell rather than trusting it.
3. **Topology arms**:
   - monolithic incumbent = the merged triangular extractor (#7713) on the
     secant systems and the same-base dense extractor on the Semaev systems
     (protocol arm 1 — already implemented);
   - chain = sequential single-wire elimination in the S_m recursion order;
   - tree = elimination along a tree decomposition of the system's variable
     interaction graph (the graph the split-graph fixtures already carry);
     decomposition search bounded (heuristic allowed; an unsuccessful
     heuristic does not establish that treewidth is large — catalog §7).
4. **Semantic bridge (machine-checked, both directions)** — the protocol's
   four checks, per cell: lift every presented-system candidate onto the
   original system exactly in F_p (zero violations); representability of
   every `expected_roots` witness by at least one presented candidate;
   identical solution sets and independent rank; no-secrets digest + mutation
   control.
5. **Random-presentation control**: a random presentation with matched
   support size, charged in full (protocol H2).
6. **Full-chain instrumentation and gates**: exactly as the frozen protocol
   (presentation search time and node count; construction cells/bytes;
   candidates; failed searches; lift enumeration; recovery; exact relation
   checks; independent rank; the #7713 discovery tuple; matrix-cell ratio
   and representation count; wall/CPU at stated isolation). Structural gate:
   identical solution sets and rank, total candidate/reference cost <= 0.90
   throughout the §5a band (w = 0, 0.1, 1 GAE + calibrated weight where one
   exists). Kill criteria verbatim from the protocol and REPORT.md §5.
7. **Seeds**: ladder seed 315 (fixture), planner search seed, control
   permutation seed, per-size target seeds — frozen before any run
   (experiment-seeds policy); every logical random stream recorded.
8. **Growing sizes**: at least four field sizes beyond the fixture, frozen
   at run time with the same ladder generator; one-system planning measured
   separately from reused planning, with the number of targets sharing setup
   stated (protocol).

## What the reconstruction must NOT claim

Per the GAG note and the Cai-Chen correction: the calculus is sound and
complete but does not by itself lower the complexity (cost stays in the
normal-form/Gröbner step); semantic completeness is not a lower bound on
cost; a smaller matrix alone does not advance the route. The run decides
H1/H0/H2 on the frozen gates; a representation-only gain is retained as
engineering, not a new ECDLP route.

## Open questions / risks

- The sibling study's 0.110x matrix-cell ratio was measured on the msolve
  engine's topology option in crypto-autoresearcher (Python); the protocol
  run is on the Rust split-graph fixtures. Whether the Rust reconstruction
  reproduces the ratio's mechanism (not necessarily its number) is the
  reconstruction's first measurable milestone.
- The tree arm's decomposition quality bounds the win; the fixtures' graph
  structure (degrees 3/4/5) may make the treewidth lever weak at this scale
  — the chain arm is the safer first measurement (the atlas lead's own
  order: prime-field m=3 all three, then m=4 chain vs tree).
- Bond-rank truncation (KN-TECH-013's second lever) is out of scope for the
  first reconstruction pass: it changes recall (chi < full), which the
  protocol's exact-identity gate forbids. Revisit only if the exact arms
  pass the structural gate and the exponent discussion is opened.
- The vault KEY remains the path of least work: if the owner unlocks the vault,
  the reconstruction is replaced by the sibling study's planner (and this
  document becomes the record of what was reconstructed).

## Execution sequencing

The protocol forbids overlap with heavy compiles or PKM-tower cells, so the
run waits for the N=21/N=20 cells to land. Implementation (steps 1-5 above)
can proceed in parallel; measurement starts in a compute window after them.