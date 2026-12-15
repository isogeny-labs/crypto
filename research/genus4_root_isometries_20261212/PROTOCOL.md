# Isometry classes of quadratic operators

Fix the two F11 genus four kernels, the 2,816 classes and the choices
of B and L in [#8008](https://github.com/isogeny-labs/crypto/blob/f8be82a8ff81be1fa3dd7b30e78bd88fd5dbd02d/research/genus4_square_isometries_20261212/README.md).
Let G be the isometry group stabilizing L setwise. Classify compatible
quadratic operators up to conjugation by G.

Test whether the relevant changes are exactly those inducing maps on
Q that commute with the action of the second power of Frobenius.
Compare reduction of that centralizer with the centralizer on Q/2Q.
Account for the reduction kernel and show how to compute the action
on stabilizing-shear orbits independently of the lift.

Reconcile the 425,984 operators and 114,688 shear orbits of #7996
with the 10,240 direct targets in #8004 and 8,064 successful orbits
in #8008. Compute the class sizes, stabilizers and square fibers,
including conjugators on both point systems and examples of the
information lost by squaring.

Include negative controls, native Rust replay and a source-linked
report. Finite geometry only, with no discrete-log solving or
inferences about ambient varieties. [pcc:unverified]
