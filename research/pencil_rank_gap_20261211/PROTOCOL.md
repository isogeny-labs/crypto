# How much can a change of frame cost?

Frozen specification for #7831, following [the conic and cubic controls](https://github.com/isogeny-labs/crypto/pull/7801).
All inputs are synthetic plane pencils. This study concerns the Hilbert function of the **base ideal**.

## Comparison

Use homogeneous degree d ≥ 3 over a prime field of characteristic p > d.
Require a reduced complete intersection and a geometrically smooth generic member.
Start each policy from the same two coefficient arrays in descending lex order X,Y,Z.

- **Given.** Use the input pair.
- **Center.** For the second form G compute q = d times the coefficient of Y^d. If q is zero, record the failed attempt and use the original pair. Otherwise divide the coefficients of XY^(d−1) and ZY^(d−1) by q using one shared inversion to obtain a,b. Substitute Y−aX−bZ into both forms. Recover the input using the inverse and check every coefficient.
- **Rebase.** Keep F, replace G by F+G, and subtract F to check every coefficient.

Treat the coefficient arrays as the common mathematical input. No policy receives a hidden change of variables. Both shears per form use triangular Taylor shifts on binary slices. In each slice of degree k, for i=k down to 1 and j=i up to k, add the shift times coefficient j to coefficient j−1 in increasing Y exponent order. Zero shifts and zero entries use the same dense algorithm. No tuning, retries, best-of selection, reused ranks or cancellation shortcuts.

For each degree n=d,…,2d−2, insert the multiples of F then G in descending lex multiplier order into a fresh pivot table. The columns use descending lex. Scan each row from the left. At a nonzero entry in a populated pivot column, subtract the pivot row times that entry on the inclusive suffix. At a new pivot invert once, multiply the entire inclusive suffix by its inverse, and store the normalized row. This fixes the dense kernel of [#7801](https://github.com/isogeny-labs/crypto/blob/f4024f7ebb1f546e52727f3155492f521b43ed8e/research/pencil_geometry_controls_20261211/verify.rs#L262). Verify all pivot prefixes and pivot units, compare the resulting quotient dimensions to the complete-intersection formula, and emit them including degrees below d. Reject a rank mismatch.

Count field additions including subtractions, multiplications and inversions separately. Sum them at unit weight for the theorem. Record zero and equality tests separately. Include setup, failed selection, transformations, rank and output checks. Multiplication by a field constant is one multiplication. Inputs already contain residues. Enumeration, array indexing, copying, integer dimension checks, serialization and allocation are outside the field metric. Record peak logical pivot-plus-current-row field slots and process peak RSS when available. The geometry admission checks and witness audit are independent validation of the supplied instances, outside the input-to-Hilbert-function problem. No wall-time comparison.

## Frozen cases

The grid input is F=X^d−Z^d, G=(X+Y+Z)^d−Z^d.
The second structured control uses F=X^d+Y^d+Z^d and G the product of Y−iZ over the first d nonnegative residues i satisfying 1+i^d ≠ 0. The lines meet at a point off F. Each gives d simple geometric intersections. The first form is smooth.

Dense controls use every monomial. In descending lex coefficient order generate F then G from the indicated positive seed by updating x ← 48271x mod 2147483647 **before** each coefficient, which is 1+(x mod (p−1)). Seeds specify reproducible generic-looking inputs. No sampling distribution or genericity claim is attached to these choices.

| Cohort | Grid (d,p) | Line control (d,p) | Dense (d,p,seed) |
| --- | --- | --- | --- |
| Development | (3,7), (4,7), (5,11), (8,11), (12,17), (16,19) | (3,7), (4,11), (5,13) | (3,11,211), (4,13,307), (5,17,401) |
| Holdout | (6,13), (10,17), (18,23) | (6,17) | (3,17,503), (4,19,601), (6,23,701) |

Check dense instances over the algebraic closure. A full degree 3d−5 span of the three partials of F certifies smoothness. A full degree 4d−4 span of F,G and the Jacobian minors certifies transversality. Preserve any failed certificate as inconclusive and exclude that instance from the promised class without replacement. Keep its diagnostic and the work of testing it. Record actual support and test for simple coordinate permutations preserving the ordered forms. This last screen is descriptive and does not establish a trivial automorphism group.

## Falsifiers and reporting

- Predicted checked output in every frame is binom(n+2,2)−2 binom(n−d+2,2), with the second term zero below d. Reject disagreement with a second implementation.
- Grid centering has no reductions. In degree d+k the original frame makes at least binom(k+4,4) reductions at the first generator's pivots. Check this exact first-block count. Check the full centered count and the analytic lower bound on the given arm before interpreting any ratios.
- Exhaust every rational projective point and parameter for each admitted case. Compare base and singular point sets in the original frame. Use [s−t:t] for the rebased member and [X:Y+aX+bZ:Z] for a centered point, up to normalization. Withhold the rebase map deliberately on grid cases. The incorrect association must be rejected by a mismatched singular witness. Compare the initial base ideal via pivot columns through 2d−2. A basis change alone must preserve it. Report observed ambient changes without predicting that every case changes.
- Validate the development records first and keep the holdout definitions fixed. One case is a single pair over one field. The three frames and any replay count once. Preserve partial rows and stop on failed assertions. Limit each cohort process to 120 seconds locally on one CPU with no cloud expenditure. Retain ordered single-case records, proofs, source, checker and visual report in this directory. The procedures measure field work for a fixed symbolic algorithm only.
