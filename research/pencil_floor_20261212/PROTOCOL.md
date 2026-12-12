# Peak memory with only a deadline

[Tracking draft #7986](https://github.com/isogeny-labs/crypto/pull/7986).
Freeze before proof. Analytic study with Lean and typesetting only.

## Comparison

Over the odd prime field of size p fix distinct labels s,t before
sampling. Pay h≥1 per independent uniform installation a, without
preview, selection or return. Pay g≥1 per sequential X²−aX+u
receipt with fresh independent uniform u. Only distinct roots give a
signed incidence row. Allow arbitrary observed prefixes, private
coins, early success and explicit terminal failure. Require one
combination of observed rows giving e_s−e_t.

Keep the sealed trace inaccessible. Commit the complete list of
edges and coefficients once in a write-only final submission.
An independent checker supplies positions and checks all claims
in one paid terminal pass. No feedback, probes or revision.
Any invalid term fails. Compare a rule requiring explicit indices.

Use #7979's word model. Charge every history including failures,
all setup, draws, rejections, repeats, exact price comparisons,
thresholds, arithmetic, movement, clearing, output and verification.
Peak M counts accessible sampler bits at all times, including timing,
retained randomness, handles, transient data, tables, reconstruction
and partial output. Allow arbitrary encodings. Report verifier
and trace space separately.

Set q=h/(gp)→∞, q=o(log p), L=log q, A=log L, fixed rational
β>1, η=q^(−β), T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational
0<C<6/2^(4/3). Require failure ≤η and every bill ≤3h+gp(T+Cδ).
Report unconditional work. No mean cap for the primary question.

## Predictions and falsifiers

Test Θ(p/L) bits for optimal expected peak and best worst-case cap.
An admissible o(p/L) mean or a necessary larger cap would contradict
the respective prediction. Seek a quantitative lower tail. Test
arbitrary mixtures and long single streams. Compare independent
schedules, full rank first and the extra mean cap
3h+gp(2A−1.5 log A+D). Test uniform order p/(1+D) from sufficiently
large fixed D to a fixed fraction of L. Identify any loss of uniformity.

Try transition records at both switches with partial blocks and
endpoint flags. Test residual risk after untouched endpoints, selection
of claims and reflection of sparse supports. Never assume a uniform
stopped word. For the upper bound reprice growing activation delays,
protected hits, packing, traversal, exposure, overflows and aborts.
A violated price or failure budget disqualifies a construction.

## Sources checked (KB)

KB unavailable. Reviewed [#7979](https://github.com/isogeny-labs/crypto/pull/7979)
§§3–11 and 21–34 for endpoint risk, cut records, startup and compact
traversal, [#7973](https://github.com/isogeny-labs/crypto/pull/7973)
for the fixed-allowance comparison, and
[Choudhari, Gupta and Sharma §2](https://arxiv.org/abs/1810.07259)
for the next-neighbor cursor. Their graph access does not supply
sampler memory. No experiments, priority or cryptographic conclusions.
