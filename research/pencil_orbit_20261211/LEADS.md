# Research leads for polynomial pencils

A **lead** is a specific question worth testing because its answer could
change a mathematical conclusion or the next research decision. A useful
lead identifies a prediction, the comparison that tests it, and a result
that would rule it out. A proof, a counterexample and a measurement have
different roles. A repeated run checks reproducibility and adds no new
independent case.

For forms A and B, the pencil consists of sA+tB as [s:t] ranges over the
projective line. A presentation specifies coordinates, ordered generators
and the algorithm's input format.

## Six directions in the original brief

| Lead | What it means | What would settle the proposed test |
|---|---|---|
| Discriminant locus | Which members are singular, and how often do the singular parameters occur as roots? | Match the discriminant to geometric singular incidences, including infinity and extension-field points. A missed or repeated root can invalidate a simple-node claim. |
| Base locus | Which points or components belong to every member? | Compute the common zero scheme and check multiplicity. A shared component or a nonreduced point defeats a transverse-base claim. |
| Hilbert function | How many independent degree-m polynomial classes survive modulo a specified ideal? | Compare graded dimensions under specialization while fixing the ideal construction. An invertible change of variables preserves these dimensions. A change under that control indicates an error. |
| Gröbner basis stability | Which leading monomials persist as parameters vary for a fixed term order? | Certify a parameter range by leading-coefficient and reduction identities. A new initial ideal is evidence of a change in that presentation. It need not change the Hilbert function. |
| Representation dependence | How much work changes when the geometry stays the same? | Use common input arrays and charge discovery, transforms, verification and the same output. To claim an unavoidable cost, prove a lower bound for every admissible frame. |
| Finite-field statistics | How frequently do exceptional parameters occur under a stated sampling law? | Compare a proved count or bound with an exhaustive enumeration or independent sample if authorized. Report the denominator, failures and exclusions. An upper bound is not a measured frequency. |

## Three leads in this study

The [frozen problem](QUESTION.md) concerns the representation lead. The
other five directions supply context or controls. They are not all new
results in this PR.

| Question | Proposed test | What would defeat the argument |
|---|---|---|
| Can mixing axes keep the first form sparse? | Restrict to two variables without increasing support and bound gaps between nonzero coefficients. | An invertible nonmonomial substitution with sublinear support in unbounded degree would refute the proposed support bound. |
| Can reordering or scaling axes evade the extra pivot work? | Check all possible leading axes and both orders of the other two. Count forced visits in a fixed range of degrees. | A mixed first direction and a sequence of frames with subquartic field work would refute the proposed minimum. |
| Can a cancelled leading coefficient escape the count? | Treat a vanishing constant separately using shifted division or elimination within one homogeneous layer. | A legal cancellation that removes the counted hits would invalidate that case of the proof. It would not by itself establish a faster algorithm. |

[Proof status and scope](README.md) · [Formal component](proof/Orbit.lean)

## Decision boundary

An intrinsic improvement must survive the relevant equivalences and
controls. This study concerns one fixed sparse rank computation.
A lower cost for this kernel cannot establish a single-target end-to-end
advantage for another task. That question still needs independent controls,
ordinary inputs, complete cost accounting and a verified final output.
The separate [#7834 audit](https://github.com/isogeny-labs/crypto/pull/7834)
remains pending checkpoint access.

## Priorities for index calculus

The next comparison should use a synthetic relation matrix over a
finite field, with one target vector fixed before sampling. A target
certificate is a checked linear combination of accepted rows equal
to that vector. These leads are open.

1. **Cost per useful relation.** Count attempted candidates, valid rows,
   repeats and increments in rank separately. Compare cheaper processing
   on paired streams and repeat the comparison on independent streams.
   A lower price per accepted row can disappear when divided by rank
   gained. A relabelling by an invertible map must preserve all prefix
   ranks and target membership if the target moves with the rows.
2. **Cost to reach one target.** Compare the first verified certificate
   with the time to span the whole space of possible relations. Can an
   arm win on full rank yet lose on the designated target? Count failed
   attempts and unfinished cases. Full rank is an upper bound on the
   rows needed for membership, and can be a poor estimate of that cost.
3. **End-to-end advantage.** Compare complete costs at equal success
   probability against a direct baseline for the same synthetic output.
   Charge setup once to this target, candidate generation and rejection,
   verification, elimination, certificate construction and checking.
   Record memory separately. If the advantage requires sharing setup
   across targets or selecting exceptional inputs, reject the claim for
   a single ordinary target.

These are evaluation questions. Even an affirmative synthetic result
would leave the comparison with generic discrete-logarithm algorithms open.
