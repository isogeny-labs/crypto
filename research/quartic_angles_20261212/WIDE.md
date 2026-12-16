# Additional non-wall control

At grid sides up to 24 there cannot be three folded coordinates pairwise separated by more than eight steps in a half-circle. Thus the original eight-step wall alternative always holds. Preserve these rows. Before grid enumeration also freeze this sparse supplement at side 192.

Take every triple with each coordinate in $\{0,4,\ldots,92\}$. Use the median product of nine integer distances (upper middle of the full sorted list) as threshold. For each retained point check all combined shifts in $[-2,2]^3$. Require at least one shifted point away from all walls by more than eight steps, at least one such shifted point exceeding the original threshold, and no such point exceeding the enlarged threshold $2^9$ times the original. Report the threshold, retained count, total shifts, away and crossing counts. These are exact finite distance checks. [pcc:unverified]
