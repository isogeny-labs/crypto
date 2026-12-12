# Can one sampler attain both memory bounds?

[Tracking draft #7979](https://github.com/isogeny-labs/crypto/pull/7979).
Frozen before proof. Written mathematics, Lean and typesetting only.

## Fixed test

Fix distinct labels s,t over an odd prime field of size p before
sampling. Pay h≥1 per independent uniform installation without
preview, selection or return. For sum a pay g≥1 per sequential
X²−aX+u receipt with fresh independent uniform u. Distinct roots
alone give signed incidence rows. Allow arbitrary prefix decisions,
private randomness, early success and terminal failure. Commit one
list of observed oriented edges and coefficients for e_s−e_t.
An independent checker supplies positions and verifies every term
in one paid terminal scan of a sealed trace. Any invalid claim
fails. No feedback, probes or revision.

Measure peak sampler bits M throughout and accessible state S
immediately before learning the second sum, zero off the switch.
Count all channels including handles, timing, retained randomness,
partial output, layout, tables, transitions and reconstruction.
Allow arbitrary variable encodings and a write-only stream only
at irrevocable final submission. Charge every history and all
word work as in #7973, including exact price comparisons, input,
roots, rejections, repeats, thresholds, storage, movement, packing,
overflow, clearing and checking. Separate verifier and trace space.

Take q=h/(gp)→∞, q=o(log p), L=log q, A=log L, fixed rational β>1,
η=q^(−β), T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational
0<C<6/2^(4/3). Require failure ≤η, path work ≤3h+gp(T+Cδ) and
unconditional mean ≤3h+gp(2A−1.5 log A+D).

## Predictions and falsifiers

Let μ=√A/L, H=pμ log(1/μ). For sufficiently large fixed D,
fixed 1≤b≤c₀D and some absolute c₀>0 impose M≤p/b. Test whether
optimal E S and best worst-case S lie between c₁H exp(−D+c₂b)
and C₁H exp(−D+C₂b), with positive factors independent of D,b.
The onset can depend on them. A cheaper eligible code or an
unavoidable larger cost refutes the respective bound. Test a
converse with E M≤p/b, allowing correlated mixtures. Compare
the separate optima, explicit indices, independent schedules
and full rank first. Distinguish an exponent order from a
leading coefficient.

Test early transition transcripts and the residual information
about a fresh suffix. Allow structured reliable sets, exceptional
rows, replacement, deliberate omissions and posterior guesses.
Do not impose a uniform law after selection. Test a construction
combining delayed activation, packing and implicit traversal.

## Sources checked (KB)

KB connector and executable unavailable. Reviewed
[#7973](https://github.com/isogeny-labs/crypto/pull/7973)
§§9–15 and 23–29 for finite cut states and startup costs,
[#7966](https://github.com/isogeny-labs/crypto/pull/7966)
§§9–15 for simultaneous control of selected omissions,
[Vigna §4](https://arxiv.org/abs/1206.4300) for unary high gaps
and fixed low bits, and
[Choudhari, Gupta and Sharma §2](https://arxiv.org/abs/1810.07259)
for the neighbor cursor and streamed traversal. The latter's
random-access graph model does not supply free storage here.
No priority, empirical or cryptographic conclusion.
