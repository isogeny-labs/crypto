# Section transcript certificate

This audit checks the finite product identities in the archived transcript of
[PR #8056](https://github.com/isogeny-labs/crypto/pull/8056).
It uses the signed integer rows as recorded. Geometry, group arithmetic and
the 2,476 earlier rows are outside the certificate. [pcc:unverified]

Run `node tools/section_evidence/certificate.mjs` from the repository root
with Node.js 20 or newer. The bundled ledger preserves component equality,
the twenty ordered panels and their signed component rows. Component IDs
follow the order in which the line coefficients first appear. Column IDs
come directly from the transcript.

To check the extraction, append the path to the original `rows.out`. The
checker compares the digest against the [pinned SHA-256](https://github.com/isogeny-labs/crypto/blob/7ab753a30fd330b4305d16c89b462ced71896adc/research/p192_section_cycles_20261213/expected.sha256),
checks all 240 recorded product occurrences against the sum of their two
components, then compares the extracted ledger to the bundled copy.

## Why the count is exact

Each pair of panels uses vertices 0 through 5 and 0,1,2,3,6,7 respectively.
Within each six-vertex panel use local positions 0 through 5. The union
of the hexagon and its two triangle controls contains these even cycles.

| Cycle | Edge used by this witness alone |
| --- | --- |
| 0–1–2–3–4–5–0 | 4–5 |
| 0–2–3–5–0 | 3–5 |

Alternating signs cancel every vertex of each cycle. The checker sums all
signed columns exactly and checks that each witness contains precisely
one of the 40 designated edges. These witnesses are independent.

Delete the designated edges. Each of the ten remaining graphs has a
triangle on 0,1,2 and five tree edges. In a vanishing sum the coefficient
at each leaf forces its incident edge to zero. After stripping the trees,
the triangle forces twice any remaining edge coefficient to vanish. This
proves independence in odd characteristic. Every component has a private
unit column, so the same argument applies after replacing the vertices by
their archived signed rows. Thus all 40 dependencies among 120 products
cancel every column, including the fixed trace. [pcc:unverified]
