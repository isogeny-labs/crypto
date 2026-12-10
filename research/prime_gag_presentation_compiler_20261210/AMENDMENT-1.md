# Amendment 1: local development resource envelope

Amendment ID: `prime-gag-presentation-compiler-20261210-a1`  
State: **frozen before any msolve invocation on a bound fixture**  
Parent protocol SHA-256:
`2255fb75b127941387b087de44d541c1e79788102044e18bc33d2c3bc922a7a1`

The parent protocol fixed one-thread solver flags, at most one genericity
recovery and no in-place resume, but omitted numeric timeout, memory and host
resource limits. This amendment supplies only that execution envelope. It
does not change the IR, systems, development/holdout split, legal search
space, measurements or decision rule.

At freeze time, source checkpoint `4287a039cd` had passed exhaustive F17 and
strict lint, and development semantic receipt `eaa5e9f21f` had regenerated
6,390 systems with zero semantic failures and **zero solver invocations**.
Therefore this amendment is pre-measurement rather than a response to solver
performance.

## Bound envelope

- local execution only; no S3;
- exactly five independent workers;
- msolve remains one thread per process;
- 120 seconds per attempt;
- at most two attempts: `-c 0`, then `-c 2` only after a genericity failure;
- kill and mark `INCOMPLETE` if observed process RSS exceeds 2,147,483,648
  bytes;
- stop launching work and mark `INCOMPLETE` if host `MemAvailable` falls below
  2,147,483,648 bytes;
- four hours overall for the complete development command;
- zero automatic task retries after timeout, OOM, signal, malformed output or
  any non-genericity failure;
- output directory must be fresh and is never resumed in place.

Every task emits a compact row. Raw input/stdout/stderr/output is retained only
for target index zero in every cell/control/family/order/sign branch, plus all
qualification and failed attempts. Whole-run hashes bind the unretained raw
stream metadata.

The holdout remains sealed. A later holdout command must use a separate fresh
output and a committed development `plan.json` as required by the parent
protocol.
