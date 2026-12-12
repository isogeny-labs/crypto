# Claim map and self-review

[Paper](../../papers/pencil-floor/floor.pdf) · [Protocol](PROTOCOL.md) · [Lean boundary and replay](proof/README.md)

## Evidence by section

| Sections | Claim and dependence | Evidence |
|---|---|---|
| 1–4 | Access model, untouched endpoints, negligible early success and infeasible independent schedules and full rank controls | Written, from #7979 |
| 5–8 | Translate test and timing deficits bound the expected excess by O(1+D) | Written, adapted from #7979 |
| 9–10 | Transition cells through two switches, partial blocks, local list concentration on extended tapes | Written, extends #7973 |
| 11 | Endpoint flags isolate the residual failure budget, charging one selected old claim | Written |
| 12 | Sequential exceptional lists and a lower tail for peak bits | Lean checks reachability and both list lengths. Probability and row span are written |
| 13 | Explicit old positions force the larger information scale | Written, uses §12 |
| 14–16 | A truncated record, missing suffix pairs and then a seven-label interval give uniform interpolation | Written |
| 17–25 | Uniform group choice, protected hits, exposure, deadlines, means and word accounting | Written, extends the construction of #7979 |
| 26–30 | Dictionaries, traversal, expansion, verifier and summaries | Written, repriced for growing group count |

The formal [receipt](proof/checks.txt) covers Reflection.lean only.
The related Lean results linked in the paper are background. Their
arguments are included in prose. No new experimental data or ledger
entry.

## Tests of the argument

- **Selected lengths.** Stop at the first specified hit or a later
  horizon. Conditional on a first-draw stop the hit is certain, while
  a fixed draw hits with probability 1/p. A record must factor into
  local cells with end decisions specified. The counting argument
  enumerates possible cells before observing the word.
- **Nearly exhausted deadline.** A per-block absence bound of 1/100
  compounded over about βL blocks would lose even against the residual
  budget. With 1/3 the local hit fraction exceeds the unconditional
  mean, and log 3 is below 4/3. Using only the whole failure allowance
  gives a divergent error bound. The two endpoint flags make the
  padded untouched event measurable without opening a hidden cell.
- **Dependence.** Duplicate an uncertain claim twice. The error
  events can coincide. Section 11 prices one selected claim. An
  allocation of extra storage on a single last sum could also bias
  a conditional peak test. Section 12 bounds each exceptional list
  before its own sum, retaining the second support's dependence on
  the first two sums.
- **Replacement.** A missed early edge can reappear. Sections 14–16
  grant all actual suffix hits. The translate test uses only granted
  edges actually seen. An unobserved edge added by fiat could touch a
  translate which was empty on the true tapes.
- **Uniformity.** The two gap lists at §15 retain constant fractions
  of their entries. Beyond twice the baseline the fixed short interval
  suffices. No error with a fixed-block implicit constant is sent
  through a growing number of blocks.
- **Memory at construction time.** For d proportional to L the old
  expression d⁴ exp(−B) diverges. The extra batches reduce it to at
  most exp(−B), with both waits paid. In the contour estimate the
  exponent 27/20 loses at most .004 in units of T, retaining margin
  over 4/3. The two smaller timeout margins in §23 also survive.
  Abort before allocation and charge failed histories.
- **System boundary.** Moving the path choice to the independent
  checker would change access. Counting its table as free sampler
  memory would defeat the cut argument. All selected rows are
  irrevocably submitted before the checker acts.

## Review priorities

Independently inspect the endpoint extension in §11, the switch
conditioning in §§12–16, the projected boundary and circuit estimates
in §§20–24 and the packing and timeout charges in §§25–29.
The draft gives orders, leaving constants and the sharp small-tail
tradeoff open. It does not bound total system storage by p/L or
establish an end-to-end complexity advantage.
