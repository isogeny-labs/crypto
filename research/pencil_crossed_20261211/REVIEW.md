# Self-review of the crossed pencil argument

2026-12-11. Written self-review, no outside mathematical sign-off.
All checks below are symbolic. No examples were counted as measurements.

## Geometry

* **Geometric scope.** The graph reduction is an equality of affine
  coordinate rings. Setting Z=0 in both forms gives no projective point,
  so nothing is lost. A singularity on a member at a base point would
  give dependent affine gradients. Simplicity of b rules this out by the
  chain rule on the graph.
* **Counting points versus parameters.** For fixed r the derivative of
  the critical value has only its parameter term because both spatial
  partials vanish. The factor t'(x)=−dn x^(n−1) is nonzero. This excludes
  repeated incidence roots, while the separate ratio equation handles
  two distinct points above the same t. No assumption that the ratios,
  roots or points are rational enters the upper bound.
* **Integrality without genericity.** In the fixed-t subtraction the
  next coefficient is n(−t)^(n−1)(−dtv/n), which cannot vanish in
  range. Thus there are at most d−2 nodes. A partition of distinct
  components has at least d−1 intersection length by plane Bézout and
  only simple transverse intersections are available. A repeated
  component would violate finiteness. As a falsifier at v=0, substituting
  X=Y annihilates A−B identically. The endpoint graph property alone
  would miss that line.
* **Orders.** In the partial resultant the factors from the first
  two leading scalars have t-exponent n². Among the n² critical pairs
  every value has order −1/n at zero and −1−1/n at infinity.
  Consequently 2n(n−1)+(d²−1)=3n². The orders are geometric. Individual
  singular parameters need not be in the ground field.
* **Symmetry.** Multiplicity n≥3 separates the two endpoints from all
  interior members, including interior members with multiple nodes.
  Restriction to y=−x^d proves every projectivity of the unordered
  reduced base acts on this pencil. Zero translation is forced for
  each affine axis by its separate degree d−1 term. Once translations
  vanish, the constant coefficient distinguishes the endpoints. This
  argument excludes antidiagonal and extension-field maps as well.

## Recovery and cost

* A relation of six derivatives has one free scalar. In the two plane
  coordinates its determinant times det M is s². The two components
  of a single nonzero relation are independent, even at identity or
  swapped mixing. After normalizing the transverse scale, J is the
  unknown mixture times the swap matrix. In particular the second
  solve uses P(w) with a positive sign. Neither solve reads v.
* Substitution into the template gives Y^d coefficient v^(d²) before
  mixing. The second leading key is XZ^(d−1), since it precedes Y^d.
  The least common multiple with X^d has degree 2d−1. The cheap kernel
  proof therefore stops at 2d−2. If the first form has zero X^d
  coefficient, the second necessarily has a nonzero one.
* The original shear test still witnesses the required constant and
  linear coefficients because all terms involving Z^(d−1) disappear
  through degree one. The singular witness in the support proof only
  certifies nonzero polynomials before conditioning. The slope count
  conditions on neither support nor the second-row constant. Repeated
  missing coefficients are counted with multiplicity by expectation.
* Recognition costs at most 107d²+22(4L+3d)+20000 before conversion,
  bounded by 1024d³ for d≥4 and L≤d². The forward and inverse work on
  both forms involves four conversions. Verification of the two vector
  columns, scalar multiple and zero pattern requires no hidden field
  search. The common output formula is cheaper than either required
  rank computation. Peak counts measure entries, not process memory.

[Lean scope](proof/README.md) · [Original frozen rules](QUESTION.md) ·
[Manuscript](../../papers/crossed-pencil-gap/crossed.pdf).
The support and density analysis reuses the proof method from
[#7851](https://github.com/isogeny-labs/crypto/pull/7851). It is not
independent benchmark evidence. Literature priority remains unassessed.
