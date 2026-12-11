# Frozen analytic question for #7851

Use [the rigid pencil of #7844](https://github.com/isogeny-labs/crypto/blob/705aeb667c79a573838a34b00d6f95858bc91601/papers/rigid-pencil-gap/geometry.tex).
Let d ≥ 4 and p > 4d be prime. Homogenize X^d−X−u and Y^d−Y−v
with Z, choosing u,v by the same least-residue separability and ratio
tests. Sample T uniformly in GL(3,p), independently M uniformly in
GL(2,p). The ordered pair is M(A∘T,B∘T) on a column of variables.
All pairs of matrices count, even if a selector fails. No retries.

Both policies get only d,p and identical dense coefficient arrays.
The baseline works as supplied. The second may choose one ambient
invertible linear substitution using deterministic field arithmetic,
comparisons and index operations. No auxiliary data, roots, tables,
secret chart or random bits. Keep the same two generators in the same
order. It may inspect their span but must apply the same substitution
to both and check it by reversing on both arrays. Certification includes
invertibility and checking the support and leading conditions needed
for the cheap kernel path. On any failure keep the original pair and
charge the entire attempt. Require O(d³) field operations for all setup,
including failed attempts. Count additions, subtractions, negations,
multiplications and inversions at unit weight. No free field computation
by integer operations. The input promise and input construction lie
outside the metric. No precomputed advice.

The output is the Hilbert function through 2d−2 computed using
[the normalized sparse kernel](https://github.com/isogeny-labs/crypto/blob/705aeb667c79a573838a34b00d6f95858bc91601/papers/rigid-pencil-gap/work.tex).
Insert every multiplier row, each degree afresh, in descending lex order
X>Y>Z with all first-generator rows first. Charge each normalized pivot
entry visited, including the leading one, and all inversions and scaling
even for units. Check outputs, leading units, ranks and ordering. Count
tests, comparisons, support changes, fill and peak logical storage separately.
No formula bypass. No elapsed-time or single-target claim.

Seek an explicit uniform threshold d₀ and polynomial P(d) such that for
all d ≥ d₀ and primes p > P(d) at least 1/2 of samples have a given to
recovered field-work ratio ≥ c d⁴ for absolute c>0, ideally with failure
O(poly(d)/p). Require a matching upper order on the full space. If false,
give a sharp replacement and obstruction in this same model. Check
incidence transport, a shortcut counterexample, and a substantive Lean
argument. No finite audit or new experiment. [#7834](https://github.com/isogeny-labs/crypto/pull/7834)
remains pending checkpoint access.
