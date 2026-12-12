# Matched three-point section certificates

Apply the [static definition and checks](../doubling_degree_20261212/PROTOCOL.md) with auxiliary-first lex to each of the five presentations in [#7917](https://github.com/isogeny-labs/crypto/pull/7917). The section substitutes an affine line for y, leaving the input x symbolic and its monic cubic equation. Each section has three distinct points. For addition the second point is fixed. These statements concern proper zero-dimensional ideals and are distinct from an unrestricted two-input addition graph.

On each of P-224, P-256, P-384, P-521 and secp256k1 take i = 1 through 32. The line joins iG and (i+32)G. The third point is −(2i+32)G. For addition use Q = 128G. The absolute point indices rule out a pole, a repeated point or a vertical line on these prime-order groups. Require all three x roots and all output coordinates to agree with OpenSSL. Check the elimination identity via interpolation at those three points. Both generator orders, no tuning or random inputs. Count only the stated forward operations. Exact arithmetic and cap failures must be visible. No speed or solver transfer claim. [pcc:unverified]

### Follow-up after the local graph checks

Keep the same 160 sections. For a single reduced block in [#7916](https://github.com/isogeny-labs/crypto/pull/7916), with the inverse guard implied by coprimality, certify the static lex degree for v > u > x at depths one through eight. Test the required units, nonconstant H residue and quadratic u residue on every section. Check the normal forms using OpenSSL and a second calculation in the quotient by the section cubic. Materialize the original static matrix at depth one as a cross-check. Label larger matrix dimensions as derived. No timing extrapolation. [pcc:unverified]

### Staged comparison

On sections 1 through 8 of each field, for every form and both generator orders, carry the three output points through eight successive local Macaulay systems. At each stage the current three abscissas parameterize the section. Reconstruct y by degree-at-most-two interpolation. Use the monic cubic with these roots, an inverse guard and the same graph equations. Check every image against OpenSSL and preserve the ordering of the three inputs. Report the peak local degree and cumulative matrix work separately from the one-block degree. Reparameterization and checks are outside the forward counters. [pcc:unverified]
