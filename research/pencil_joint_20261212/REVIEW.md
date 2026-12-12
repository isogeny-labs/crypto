# Claim map and self-review

[Paper](../../papers/pencil-joint/joint.pdf) · [Protocol](PROTOCOL.md) · [Replay and formal boundary](proof/README.md)

| Sections | Claim and dependency | Status |
|---|---|---|
| 1–4 | Incidence criterion, endpoint price and independent schedule and rank controls | Written |
| 5–8 | Trapping translates and charging deficits on fixed tapes give the timing budget used in §19 | Written, adapted from #7973 |
| 9–11 | Condition on transition records, grant reliable prefix edges, charge an unbacked claim by posterior risk | Written, extends #7973 |
| 12–13 | Dilation estimate from #7966 and deletion of arbitrary reliable labels before sampling the suffix | Lean checks finite exceptional counts and surviving coupon bounds in §13. Field substitutions, coprimality and spectral estimates are written |
| 14–17 | Fixed suffix missing sample, simultaneous templates, opposite marks, count short descriptions | Written, extends #7966 |
| 18–20 | Union fixed cuts, integrate and center on the same histories, then apply convexity to random peak | Written |
| 21 | Separate peak and switch optima and explicit receipt positions | Written |
| 22–30 | Staggered access, timeout, exposure and cost ledger | Written, adapted from #7973 |
| 31–36 | Packed traversal, irrevocable submission and switch restoration under one peak cap | Written, combines and extends #7973 and #7966 |

## Checks against false transfers

- Fix one label and stop a tape at its first hit or a horizon. Given
  a first-draw stop with horizon greater than one, that draw hits with
  certainty. A fixed prefix has hit probability 1/p. Sections 7 and
  14 test extended deterministic prefixes before any selection.
- Reliable early edges can all concentrate on one side of a chosen
  progression. A bound on their number gives no pointwise survival
  guarantee there. Section 13 counts damaged slopes and damaged
  rows separately, before applying the template bound. Merely adding
  all early labels to the rare suffix omissions could swamp their count.
- A coupon absent from the early record can arrive again. The decoder
  in §11 grants replacement and bounds the risk of one selected claim.
  It never multiplies the risks of different claims.
- A fair mixture of peaks m and 3m has mean 2m and exceeds it half
  the time. Selecting histories by final peak can even reveal a suffix
  hit if extra space was allocated on just that event. Section 18
  unions deterministic tests first. The random cut is for analysis only.
- Storing the packed list alongside a dense temporary bitmap would
  invalidate a uniform peak bound. Section 35 restores directly into
  the final group layout, charging both copies during conversion.
  Overflow triggers failure before excess allocation.
- Allowing the checker to pick the path would transfer relation
  selection out of the sampler. Every edge must be committed first.

## Review priorities

Check conditional independence in §§9–11, uniformity over templates in
§§14–17 and the deficit integral in §19. Check the startup and timeout
charges against §§28–30, and directory and temporary storage against
§§31–35. The asymptotics take the field size to infinity for each
fixed parameter choice. Exact constants, a growing-parameter theorem
and end-to-end performance outside the model remain open.

The Lean gate and fresh replay cover the stated combinatorial core.
Typesetting and source inspection supply no independent verification
of the remaining arguments. No experimental runs or checkpoint use.
