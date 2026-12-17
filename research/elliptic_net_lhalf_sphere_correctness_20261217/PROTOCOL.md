# Frozen protocol: sphere isolation and digit recovery

Date frozen: 2026-12-17. Scope: Sections 3--4 of Kaiyi Zhang,
"Elliptic Curve Discrete Logarithms in L[1/2] Time", Hexagon
2612.02490v1. This protocol does not test Sections 5--10 or Appendix A.

## Question

Assume a coordinate-computed gate `Omega(i)` is nonzero exactly at the
indices satisfying `[i]P = Q`. Does the paper's sphere sum isolate a unique
supported index, and does recursive digit restriction recover that index?

## Frozen inputs

All inputs are public deterministic toy fixtures; no random stream is used.

1. `F_13`: `y^2 = x^3 + x + 1`, `P = (4,2)`, `ord(P) = 9`.
2. `F_47`: `y^2 = x^3 + x + 8`, `P = (0,14)`, `ord(P) = 49`.
   Every admitted affine target `Q=[k]P`, `2 <= k < 49`, with an admissible
   rank-two net is tested at radix `B=3`, digit length two, and the nearest
   multiple-of-nine center.
3. `F_17` absence control: `y^2 = x^3 + x + 5`, `P=(3,1)` of order 3 and
   `Q=(5,4)` of order 5, with annihilator 15.
4. Synthetic semantic controls over `F_47`: one valid unique-support sphere;
   one extra false support; and two nonzero weights `1,-1` on one sphere.

The native evaluator is
`sphere_controls.rs`; the Lean statement is `lean/SphereIsolation.lean`.

## Observables

- admitted coordinate targets and support probes;
- support mismatches against direct point multiplication;
- isolated sphere sums equal to the supported gate value;
- recovered indices whose point is exactly `Q`;
- absence-control nonzero sums;
- rejected corrupted-support and cancellation controls.

## Acceptance and falsification

The component passes only if every admitted target has zero support mismatch,
its selected sphere has exactly one supported index, the sphere sum equals
that gate value, the recovered index verifies `[i]P=Q`, the nonmember control
has no nonzero sphere, and both semantic mutations are rejected. Any false
nonzero branch, cancelled multi-support sphere accepted as empty, or wrong
recovered point falsifies the component. [pcc:unverified]

## Cost and interpretation

The evaluator enumerates toy spheres and reports counts, not timings. It is a
semantic control, not the accelerated evaluator and not a performance result.
A pass does not support the nodal-degeneration identity, Gaussian-sum routine,
single-tape accounting, complete ECDLP algorithm, or `L[1/2]` runtime.
[pcc:unverified]

## Sources checked

- Primary preprint: `research/elliptic_net_lhalf_20261216/upstream/paper.pdf`,
  Sections 3--4 and proof of Theorem 1.2.
- Imported exact evaluator: `src/cryptanalysis/elliptic_net_lhalf.rs` and
  `src/cryptanalysis/elliptic_net_lhalf/search.rs`.
- Formal gap map: PR #8448,
  `research/elliptic_net_lhalf_formal_20261216/notes/roadmap.md`, gap G3.
- Assessment and experiment ranking: PR #8503, `ASSESSMENT.md` and `IDEAS.md`.
- KB unavailable: no research-KB MCP tool was loaded and the repository
  wrapper found no `research-kb` executable.

