# Exact replay outputs

The three JSON files record the frozen witness, the recorded-row control
search, and the held-out comparison. They include the selected control
row IDs, modular survival checks, and witness coefficients. Read
[FOLLOWUP.md](../FOLLOWUP.md) for the results and interpretation.

The replay reconstructs the two full ledgers in a temporary directory.
It checks the ledgers and these three outputs against the five digests
in the parent directory, then compares each JSON file byte for byte.
