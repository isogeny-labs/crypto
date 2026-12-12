# Replay record

The December 10 producer run used Python 3.12 and NumPy 2.3.5, with seed 20261210 for selecting the seven transverse slices on synthetic curves. The archived source and stdout preserve that run. Running the source archive again reproduced the archived output byte for byte. [pcc:unverified]

The December 12 producer run used Rust 1.100.1 on the Cloud x86-64 executor. It reused the accepted coordinates from the December 10 run. Each row of the fixture file contains the prime, followed by ordered pairs of coordinates on the curve y² = x³ + x + 1. The final pair is the target and the others are the fixed prefix. This run uses no random inputs. The two presentations are evaluated on paired geometric instances.

The native run rebuilt all 254 signed prefixes, checked the section norms, and computed the exact evaluation ranks. Two executions returned the same CSV byte for byte. The recorded degree is coordinate-ring regularity from the finite Hilbert function, with the hypotheses and the separate Macaulay bound derived in the report. This is a correctness replay on selected fixtures. There were no timing measurements and no leaderboard or benchmark records change. [pcc:unverified]

Use the commands in [the report](../REPORT.md#exact-replay) to replay the Rust checks. To reproduce the earlier exploratory record, run `python evidence/original-replay.py.txt` from the study directory with NumPy available and compare with `evidence/original-verification.txt`.
