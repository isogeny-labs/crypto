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

## Which inputs were held out?

The ten panels used 60 distinct census fibers, six per panel. The nine
follow-up panels introduced 54 fibers beyond the first six. In each panel,
the mixed design shares four secants with the original design. Both the
cycle and the control use the same six components twice each.
These are paired comparisons. [pcc:unverified]

The rational points have a different history. The earlier spread schedule
used pool indices 500–511. They appear again as 12 of the 20 tangent
anchors, including 10 of the 18 in follow-up panels (indices 502–511).
Describe the holdout at the level of the census fibers. Treating all tangent
anchors as fresh would overstate how much data was held out. [pcc:unverified]

Run these checks from the repository root, passing the directory containing
the four archived files `rows.out`, `accepted.json`, `census.json` and
`first.json` from the replay in #8056.

```sh
node tools/section_evidence/controls.mjs "$archive"
node tools/section_evidence/test-controls.mjs "$archive"
```

The audit pins all four files by SHA-256. It independently reads the first
occurrence of each census fiber and checks the recorded assignments, contact
trace multiplicities, source labels, reported ranks and signed sums.
The test first checks the complete control record. It then changes individual
records in memory after digest validation and checks the rejection reason for
each of 14 mutations. A digest comparison alone cannot satisfy these tests.

## Pooled count

Two additional checks use the four original files plus the four second-pass
shards named `verified-0.jsonl`, `verified-256.jsonl`, `verified-512.jsonl`
and `verified-768.jsonl`. Each shard has a pinned digest. [pcc:unverified]

```sh
node tools/section_evidence/pooled.mjs "$archive"
node tools/section_evidence/test-pooled.mjs "$archive"
```

Numeric column IDs beyond the first pass are local to their transcripts.
The pooled audit compares the recorded x coordinates, which identify the
archived finite points up to negation. The audit takes the recorded curve
points and the second-pass convention of adding each residual once as
inputs. It checks the following facts in the saved data. [pcc:unverified]

| Batch | Rows | Evidence for the count |
| --- | ---: | --- |
| Baseline | 428 | Each row has a signed unit in a private column. |
| First pass | 1,024 | Each row has a private signed unit outside the baseline, generator and fixed trace. |
| Second pass | 1,024 | The 1,898 residual identities occur once each and are absent from all previous columns. |
| Products | 120 | The 80 components have 122 distinct residual identities outside the earlier batches and the component anchors. |

In any cancellation, the last batch's private component labels force each
component's **total** coefficient to vanish. This removes the entire
product contribution, including the fixed trace. Then each earlier batch
in reverse order forces its individual row coefficients to vanish.
Consequently the 40 product identities account for all cancellations among
2,596 recorded rows, and the rank after omitting the generator and fixed
trace is 2,556. Seven negative controls cover changes to the baseline,
a first-pass coefficient, shard order, an anchor and three identity
collisions. [pcc:unverified]

## Smooth sections in the two archived passes

The smoothness audit uses the same pinned archive as the pooled count.
Run both commands from the repository root.

```sh
node tools/section_evidence/smooth.mjs "$archive"
node tools/section_evidence/test-smooth.mjs "$archive"
```

The 2,048 saved conics have nonsingular homogeneous quadratic matrices
and distinct equations up to projective scaling. The check takes a
determinant over the base field and normalizes the first nonzero
coefficient of each form. The test exercises projective duplicates,
singular forms and truncated coefficient lists. [pcc:unverified]

| Recorded support | Count |
| --- | ---: |
| First-pass residual identities | 1,915 |
| Second-pass residual identities | 1,898 |
| Residual identities shared between those sets | 0 |
| First-pass residual identities used as second-pass anchors | 1,915 |
| Occurrences of those anchors | 2,533 |
| Rows containing the fixed trace in the first and second passes | 1,024 and 715 |

The counts identify signed elliptic columns by their recorded x coordinates.
The two residual sets are disjoint, so a quartic place cannot appear as a
residual in both passes in this data. The observed overlap concerns first-pass
residuals promoted to second-pass anchors. [pcc:unverified]

After discarding the fixed-trace and generator columns, the private-column
certificate gives rank 2,048 on the smooth rows and rank 2,476 with the
baseline. Both left nullities are zero. Thus the archive supplies no
combination retaining the fixed trace after elimination. The result covers
these conics and their recorded traces. Other smooth families that share
residuals on both sides are outside the dataset. [pcc:unverified]
