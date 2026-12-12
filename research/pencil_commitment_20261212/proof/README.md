# Two finite steps of the adaptive bounds

Use Lean 4.34.1 and bundled Std. From here run

```sh
dest=$(mktemp -d)
lean -o "$dest/Commitment.olean" Commitment.lean
LEAN_PATH="$dest" leanchecker --fresh -v Commitment
```

From root use
`tools/lean/proof-gate.sh research/pencil_commitment_20261212/proof/Commitment.lean`.
The [checks](checks.txt) record version, axioms, hash and replay.
Generated declarations are included in the gate.

## Lower bound on the frequency of gaps

`Commitment.two` and `cross` control products in the induction for
`gapSupport`. List one nonnegative count Z per equally likely word
of first receipts, counting missing pairs with one edge on each side.
Then (sum Z)^2 ≤ number of nonzero words times sum Z², including zero
words and multiplicities. Dividing by the squared number of words gives
the support bound in §5. The combinatorial moments and concentration
over the unseen second coefficient are written proofs.

## Upper bound on extra second draws

`partialCost` and `totalCost` sum the reciprocal extension over
all possible retained lengths. For K=n+1, take T equally weighted
words, C(i) the count with retained length at most i, C(0)=0 and
C(i)=T for i≥K. Set S=K! and w(i)=S/i on indices 1 through K.
For i from 1 to K−1 the drop times i(i+1) equals S. The hypothesis
C(i)≤B i(i+1) is imposed only before saturation. Then dividing
the cost by TS gives E[1/k] ≤ 1/K+(K−1)B/T. Choose B by rounding
up the written probability coefficient times T. The rounding error
can be removed by repeating every word with the same multiplicity
and taking the infimum. This scaling is a proof device only.

Lean does not check the geometry, stochastic reductions, stopping
rules, limiting arguments or implementation ledger.
