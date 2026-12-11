# Written proof review for #7861

Self-review, 2026-12-11. External mathematical review and a literature
priority audit remain open. These are algebraic checks only.

## Geometry and recovery

* On Z=1 the vertical derivative has constant term 1 and degree d−1
  in x, so x cannot vanish at an incidence. If the second x derivative
  vanishes, t cannot vanish. The mixed derivative then makes the
  Hessian invertible. For distinct y the four interpolation conditions
  use coefficients 0 through 3, present independently. The other
  two affine patches and B are treated separately. The simultaneous
  open set does not require one specialization satisfying incompatible
  witness tests.
* The image discriminant uses the reduced equation. The marked incidence
  is smooth with independent first jets. At a unique isolated singularity
  the map is finite locally. At a node the formal implicit equations
  give its reduced image. At two marked points the two linear evaluation
  functionals are independent even for nonrational points. Thus a
  squarefree binary restriction certifies the geometry over the closure.
  Its degree bound uses degree N in the form coefficients followed by
  degree 2N−2 in the binary coefficients.
* Under the specialization D=Y³ Z^(d−3) the four projected derivatives
  occupy distinct slots. The common annihilator then follows from the
  nonzero minor condition for general D. The minors of the two linear
  relations determine the original basis modulo a common linear factor.
  The quotient quadrics have no common divisor. Recovering h from its
  square differentiates once and never requires a square root.
* A projectivity fixing the base as a set acts on the full pencil since
  the transverse base ideal is saturated and generated in degree d.
  The intrinsic construction determines the ordered directions over
  the algebraic closure, excluding permutations before comparing scales.

## Cost and conditioning

* Setting Z=0 does not kill Y^d. In the support witness take the complete
  homogeneous restriction including both leading tail coefficients.
  For the quotient, a transverse line through a smooth nonbase point
  gives a simple pole. The degree-m translation coefficient of its
  principal part has order −m−1, which cannot cancel against regular
  terms. The extension-field witnesses prove nonvanishing before the
  prime-field root bound. There is no sampling of singular substitutions.
* At T=I, inputs A+B,B have bounded initial support but k first-block
  hits on multiplier X^k. This disproves a constant-hit inference from
  sparsity. For a generic first row the j=0 pivot of each group has X
  exponent d−1 and all subsequent U pivots have exponent at most d−2.
  Their Z exponents prevent other groups from intervening. For first
  generator B the extra B part in the second row may require a second
  hit. Both are charged. This is a statement about this frame.
* Each first pivot has at most 27 terms and an R pivot at most 27d.
  A mixed row can hit just one R pivot. Current-only copies can cost
  more than the field visits. The support bounds allow these copies.
  Only one large pivot per Z group lives at once. The estimate
  2 binom(d+1,4) ≥ d⁴/24 already holds at d=14 and the factors
  (1−1/d²)(1−2/d) increase thereafter.
* Ordered recovery uses the two coefficient columns after the diagonal
  axis scaling. Their zero pattern is unchanged. Temporary certificate
  calculations do not alter the kernel inputs in the frame arm.
  The identity control tests the normalized shape up to scale directly.
  Event probabilities are conditional on each certified pencil and
  every fixed M. The proof never treats reruns as independent evidence.

[Lean map](proof/README.md) · [Frozen model](QUESTION.md) ·
[Manuscript](../../papers/lefschetz-pencil-gap/lefschetz.pdf).
