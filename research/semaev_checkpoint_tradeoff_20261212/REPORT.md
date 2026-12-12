# Exact checkpoint tradeoffs for Semaev membership recurrences

**Standing** Written argument and exact producer replay. Independent review and Lean formalization remain pending. [pcc:unverified]

Fix \(m\ge3\), a finite non-2-torsion target on a nonsingular short Weierstrass curve over \(\mathbb F_p\), \(p>3\), and a monic degree-\(b\) base polynomial. Work on the affine chart of the target-conditioned section whose norm has full degree \(m\). Put \(a=b-m\). In the reversed monic quotient recurrence, choose any \(k\) of the \(a\) positive quotient-coefficient indices to retain as variables. Expand the others by direct substitution. Include every retained definition and the \(m\) remainder coordinates in the input.

For \(D\ge3\) there is a checkpoint pattern with at most input degree \(D\) and exactly \(k\) checkpoints **if and only if**
\[
a-k\ \le\
\left(\lfloor D/2\rfloor-1\right)
+\left(\lfloor(D-1)/2\rfloor-1\right)\lfloor k/m\rfloor.
\]
This is an exact feasibility criterion for the stated class and raw degree. In particular, at fixed \(m,D\) it forces linearly many checkpoints as \(b\) grows. For \(m=3\), materializing the complete affine degree slice in such a bounded-degree representation still requires \(\Omega(b^3)\) columns, the same ambient-width exponent as the full compact slice in [PR #7872](https://github.com/isogeny-labs/crypto/pull/7872). [pcc:unverified]

## 1. Dependency paths after substitution

Let \(q_i\) denote the coefficient of reversed index \(i\) of the monic norm, with \(q_0=1\), and let \(M_j\) be the analogous base coefficient. Quotient coefficients satisfy \(w_0=1\) and
\[
w_j=M_j-\sum_{i=1}^{\min(m,j)}q_i w_{j-i},\quad 1\le j\le a.
\]
For a retained \(j\) use a variable \(y_j=w_j\) and its defining equation. For output \(j=a+s\), with \(1\le s\le m\), use the same expression except that only predecessors \(\le a\) occur. These \(m\) outputs are the remainder. This system is triangular in the retained variables. Evaluating it on any section fixes the retained values uniquely, and its tails vanish exactly when the norm divides the base. Squarefree input forces distinct roots.

Each coefficient of a retained variable is a sum over decreasing paths from an output to that retained index, with internal vertices all unretained and step lengths in \(\{1,\ldots,m\}\). A step of length \(i\) gives factor \(-q_i\). Fix endpoints. If any path exists, inserting all unretained indices between them gives the unique longest path, because inserting an intermediate vertex can only shorten its adjacent step lengths. This also respects the tail restriction, since no internal vertices exceed \(a\). The degree-two part of every \(q_i\) is nonzero. In fact [PR #7874](https://github.com/isogeny-labs/crypto/pull/7874) identifies these top parts with the coefficient map for \(m-1\) summands on the section boundary, where the forms are linearly independent. Consequently the longest path gives a nonzero top product, with degree exactly twice its length. Shorter paths cannot cancel it.

The constant terms similarly sum paths to the base constants \(M_j\), including \(M_0=1\). When the path to zero exists and uses all the available unretained vertices, any path stopping at an intermediate base constant is strictly shorter. This proves the same noncancellation for the maximum that comes from the initial block without retained variables.

## 2. Degree of an arbitrary checkpoint pattern

Partition the unretained indices into components by connecting successive unretained indices when their gap is at most \(m\). A break between components therefore contains at least \(m\) consecutive retained positions. No dependency path can pass through a break, since its internal vertices are unretained. Thus a path can use unretained vertices from at most one component.

Let a component have \(t\) unretained indices. Take the first index immediately after it as an output, either a retained coefficient or the first tail, and take the index immediately before it as the source, either retained or zero. The full path has length \(t+1\). If its predecessor is retained, its contribution includes the corresponding variable, and its exact degree is \(2(t+1)+1\). If its predecessor is zero, its exact degree is \(2(t+1)\). No other path using that component has higher degree, since it cannot use more than \(t\) internal vertices. Taking the maximum therefore gives the exact input degree. A direct edge between retained indices gives at most degree three. If there are no unretained indices, the degree is three when \(a>0\) (a tail uses the last checkpoint with a nonzero degree-two coefficient), and two when \(a=0\).

## 3. Optimizing all checkpoint locations

Let \(h_0=\lfloor D/2\rfloor-1\) and \(h=\lfloor(D-1)/2\rfloor-1\). If a component begins at index 1 it can contain at most \(h_0\) unretained indices. Every component with a retained predecessor can contain at most \(h\). At most \(\lfloor k/m\rfloor\) breaks are possible, giving the claimed capacity bound \(a-k\le h_0+h\lfloor k/m\rfloor\), since \(h_0\ge h\). Conversely fill an initial unsaved run to capacity \(h_0\), then place \(m\) consecutive saved indices before each subsequent unsaved run of capacity \(h\). Stop when all unsaved indices are assigned and put surplus retained positions last. This constructs every admissible \(a,k,D\); when \(h=0\) no further unsaved runs are needed. For \(D=2\) the only feasible case is \(a=0\).

For fixed \(D\), the formula gives \(k\ge m(a-h_0)/(m+h)\), interpreting a negative right-hand side as vacuous. When \(a\) grows there must be at least one retained index, and the system has a degree-three or higher input monomial. At \(m=3\), any full ambient Macaulay slice at a degree covering the inputs therefore has at least \(\binom{k+5}{3}=\Omega(b^3)\) columns. The result leaves structured sparse storage, polynomial row transformations, other auxiliary-state choices, and the actual solving degree open. The width conclusion is for a full ambient slice. It is not a time bound on arbitrary membership solvers.

## Exact replay

The Rust checker expands all checkpoint selections in the fixed synthetic panel and computes the exact maximum degree in the section and checkpoint variables. It compares both the degree for each pattern and the optimum for each cap against the theorem. Its controls use independently computed monic long division and group-law witness enumeration. Given a valid section, perturbing the first retained state makes its defining equation fail. The enumeration is a verifier, outside the input to the tested recurrence. [pcc:unverified]

Across 14 target cases, the checker examines 1,070 checkpoint patterns. At three summands and base size 11, degree 6 requires at least five retained coefficients, and degree 8 requires at least three. The minima are attained for the hit, multi-hit and miss fixtures. The CSV records the optimum for each tested cap. [pcc:unverified] [Fixture fields and sizes](fixtures.csv) · [Replay output](replay.csv).

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes replay.rs -o /tmp/semaev-checkpoints
    /tmp/semaev-checkpoints > /tmp/semaev-checkpoints.csv
    diff -u replay.csv /tmp/semaev-checkpoints.csv

![Exact checkpoint optima for three summands. Each plotted curve uses one synthetic fixture and every checkpoint pattern was tested.](regularity.svg)

## Prior art

The norm chart and the pure remainder obstruction are from the preceding drafts. The exact capacity formula here treats arbitrary positions of individually retained coefficients. A bounded prior-art search used repository reports and the established quotient-norm construction. Publication priority remains unverified. [Direct remainder proof](https://github.com/isogeny-labs/crypto/pull/7874) · [Isogeny Labs quotient-norm protocol](https://github.com/isogeny-labs/crypto/blob/8140da2ea7eca31e6b101031a41234f9e4ae10ea/research/primefield_ic_elliptic_normal_secant_20261130/PROTOCOL.md).
