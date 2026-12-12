# Frozen controls for the heat correction

Commit this protocol and its hash before measurement. These are mathematical examples and synthetic tests only. [pcc:unverified]

* **Heat.** Test the heat evolution and its power transform with exact derivative recurrences. Check scales across the center and far tails, including a failure outside the intended tail range or an omitted term. Keep analytic uniformity separate from finite checks.
* **Stress.** Check the full two by two block including the velocity derivatives, determinant compression, contact identities and cancellation of the first derivative and second heat derivative. Bracket the permitted heat power and optimize its coefficient by exact signs. Check the pure and trace margins, wall contribution and a rejected excessive power. Preserve failed candidates and corrected controls.
* **Distance.** Check mixed group product estimates, intercept and the cap at small radius. Test noncommuting examples, wall and bridge margins. Include a failure of a naive metric or a missed sector.
* **Transfer.** Test how the critical line differs from general displacements, the two-radius accounting, strict rank and shell inequalities, the balanced logarithms and the remaining gap to the upper bound. Do not claim a class-count change without a separate transfer argument.
* Deny Rust warnings, enable overflow checks, hash sources and outputs and compare transcripts. Replay in isolation through #7995. These checks cannot establish analytic or geometric results.
