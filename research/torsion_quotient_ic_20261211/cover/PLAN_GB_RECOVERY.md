# Explicit Gröbner-basis recovery after built-in genericity repair

Date: 2026-12-11. Written after the `-c2 -d4` pass and before reading any `-g2` output.

The `-c2 -d4` pass completed the genericity-repair logs for the nine difficult cells but left the
rational-parametrization output files empty. It also appended a second F4 computation after adding
msolve's extra variable. The original system's F4 sequence is retained as an exact prefix; the full
sequence change is an instrument change and will be reported, not hidden.

Run all 24 byte-identical planted inputs with `-v 2 -t 1 -c 2 -d 4 -g 2`. The only new flag, `-g 2`,
requests the full reduced Gröbner basis. Raw files go under `gb_inputs/`, `gb_logs/`, `gb_outputs/`,
and `gb_time/` with the same 1200-second/16-GiB limits.

Recovery will use the reduced basis of the **original m-variable system**, before msolve's optional
extra-variable repair. Rust will parse that basis and enumerate ordered tuples from the unchanged
base x-fibres. A tuple is recovered only if every original input polynomial has exact normal form
zero under the parsed reduced basis. For each recovered x-tuple, Rust enumerates point signs and
checks the group sum against the original target (the planted sign choice must give R). Thus the
planted relation is recovered explicitly from the Gröbner-basis representation and verified against
the original system and group law, not inferred from process exit status.

Record per-cell recovery, the recovered x-tuples, original-system F4 maximum/sequence and matrix
work, any appended genericity-repair degrees/work separately, wall time, and RSS. Compare the
original F4 prefix with the original planted run. Any changed prefix degree is an instrument fault.
The full extended sequence is also compared and its additional rounds are reported explicitly.
First-fall and field multiplications remain NA unless directly printed.

If the original-system reduced basis cannot be parsed or the planted tuple does not reduce to zero,
recovery remains no for that cell and the exact reason is reported. All 24 attempts are retained.
