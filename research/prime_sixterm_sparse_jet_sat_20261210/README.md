# Prime-field six-term sparse-jet SAT locator

This directory tracks the prospective experiment frozen in
[`PROTOCOL.md`](PROTOCOL.md). It tests whether the classical
Frobenius–Stickelberger seven-jet condition becomes a useful six-term locator
when encoded directly as weight-six sparse linear decoding, rather than as a
nonlinear EC-sum circuit or a cubic 3+3 table. `[pcc:unverified]`

Current state: protocol frozen; no candidate source, truth census or solver
measurement has been generated. The prospective model-blocking correction in
[`PRE_SOURCE_AMENDMENT.md`](PRE_SOURCE_AMENDMENT.md) has precedence over the
original mutation item. Draft tracking PR: #7752.

The candidate receives only public curve, base-point and residual coordinates.
Scalar labels, planted supports and direct truth sets are forbidden solver
inputs. All artifacts for this lane remain in Git; S3 is not used.
