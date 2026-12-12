# Claim map and self-review

[Paper](../../papers/pencil-scan/scan.pdf) · [Protocol](PROTOCOL.md)
committed at 2f8ad9da02 before proof.

The new result concerns the **information required by one sampler**
with one paid verification pass. The estimates in §§2–8 and 17–24
adapt [#7962](https://github.com/isogeny-labs/crypto/pull/7962)
so this paper can be read independently.

| Sections | Claim and support | Status |
|---|---|---|
| 1–4 | Component criterion, early exits, endpoint cap and two infeasible controls | Written. A direct edge can suffice at rank one. |
| 5–8 | Translate obstruction and mean localization for ordinary access | Written. Fixed prefixes and unconditional charges. |
| 9 | A single selected unreliable claim risks failure. Omitting both sides of a path limits the fraction of bad future sums. | Written. Distinct sums or an explicitly charged exception. |
| 10 | The fourth moment bounds the dimension needed to cover the high-load columns. | Written. Uses small positive fractions, a real singular value decomposition and a volume comparison. |
| 11–12 | Uniform missing sample, mark count and smoothed deficiency bounds simultaneously over that cover | Written. The random subset is auxiliary and never given to the sampler. |
| 13 | After removing the core, a small candidate set remains even with leakage and approximation error. | [Coverage.residual](proof/Coverage.lean) checks the row and column implication (6). [Map and audit](proof/README.md). Field and probability bridges are written. |
| 14–15 | Short strings cannot cover enough typical samples. Integrating in the prefix gives the e^(−D) dependence. | Written. Expectation also lower bounds a cap. |
| 16 | Strict control by reliable positions | Written. Uses the new residual estimate before counting positions. |
| 17–22 | Two timeouts, lift, exposure, boundary span, risk and mean | Written. Earlier finite lemmas on exposure and span are referenced in #7959 and #7962. |
| 23–25 | Threshold arithmetic, charged final scan, overflow and packed missing edges | Written. Construction uses one sufficient fixed allowance plus optional extra first draws. |
| 26 | A bounded-mean random top-up prevents a fixed positive high-probability constant. | Written counterexample with a finite coin cap. |

## Stress points

1. **A stopped tape is biased.** At a first hit the final coupon
   is certain. The sample in §11 comes from a deterministic prefix
   that may extend past the switch. Conditional on only coins and
   the first sum, exchangeability gives a uniform subset even with
   the fallback. Every use after selecting a state goes through a
   simultaneous event or an unconditional union over strings.
2. **Posterior presence differs from position.** Reversing two
   receipts preserves the bitmap while exchanging their indices.
   A single unavailable term already risks failure even if every
   other guess is perfectly correlated. We allow a small number
   of false predictions, charging up to 2r extra slopes per leak.
   Repeated sums are charged separately because an edge then need
   not specify the tape.
3. **Collisions can dominate.** For a fixed slope all r labels
   s+iλ can be omitted together. A row count with unit column
   capacity fails. At the other extreme a bound of r everywhere
   loses the useful power of r. Section 10 approximates heavy
   columns, §11 limits their support via opposite marks, and §14
   limits sample loss to the induced core. The net never has to
   be computed by a paid policy.
4. **Uniformity has a cost.** A hard poor-row cutoff can change
   by 4r² on one swap. Smoothing divides this sensitivity by d₀.
   The resulting exponent has order m₀ r^(−1/5), which dominates
   the log cover size O(p r^(−8/5) log² r). Here m₀=p r^(−1+o(1)).
   No union over all possible omissions would be justified.
5. **The record covers only part of the missing set.** The residual
   list is computed from the record alone. Poor rows are restored
   in (6). Removing them from that list using the hidden sample
   would invalidate the code count. Free string boundaries and
   all feasible first lengths are granted to the decoder.
6. **Mean allowance and peak.** In §15 the integrated upper bound
   on the deficit uses the sharper first inequality of (3) to absorb
   the cost of rare long blocks. The fixed allowance can affect the
   onset of asymptotics. The geometric top-up in §26 has bounded mean
   and unbounded limiting support. The construction retains the
   working bitmap until packing, pays for temporary storage, clearing,
   decoding, reconstruction and the trace, and claims no peak saving.

Independent review priorities are the cover error set in §10,
the simultaneous concentration in §§11–12 and the integration
in §15. The deadline relies on the price precision of §23 and the
slack in §21. There is no external performance conclusion.
