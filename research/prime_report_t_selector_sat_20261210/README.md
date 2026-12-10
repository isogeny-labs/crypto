# `Report_T` two-selector SAT discriminator

Status: preregistered, outcome-free experiment. No candidate solver had been
invoked when this directory was created. All eventual measurements are
`[pcc:unverified]` until independently promoted.

The experiment targets the highest-ranked open prime-field relation-oracle
primitive in `research/prime_field_lead_assessment_20261208/REPORT.md`:

```text
Report_T(A, B) = {(i,j) : A[i] + B[j] is finite and D_K(x(A[i]+B[j])) = 0}.
```

It does not rerun the failed eight-slot selector formula. The candidate has
two binary indices, two public coordinate muxes, one exact homogeneous
secant/tangent step and a homogenized power-of-two Dickson recurrence. The
direct `n^2` scan exists only behind the independent truth/verifier boundary.

The frozen protocol, arms, controls, stop rules and promotion boundary are in
[`PROTOCOL.md`](PROTOCOL.md) and [`protocol.json`](protocol.json).
[`PRE_SOURCE_AMENDMENT.md`](PRE_SOURCE_AMENDMENT.md) replaces the original RCB
addition before source execution because the F8191 fixture has rational
2-torsion. Source and compact Git artifacts will land in later commits. S3 is
intentionally unused.

