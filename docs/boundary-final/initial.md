# How to close the boundary comparison

The strict local result of [#8280](https://github.com/isogeny-labs/crypto/pull/8280)
and the two-percent theorem of [#8289](https://github.com/isogeny-labs/crypto/pull/8289)
suggest a finite exclusion test at a budget slightly *above* the
known minimum. In the already reduced window, discard any region
proved wholly inside the two-percent chart. Require strict exclusion
on every remaining region. This avoids asking a strict separator
to distinguish the minimizing point from itself.

There are two changes of coordinates. The ordering of the light
root shares chooses which of the two low bits to call first.
The XOR chart of the heavy square then permutes heavy indices
only. This second operation is bookkeeping. The cost equations
continue to use actual directed differences for the cross links.

In the successful chart the heavy indices are shifted by three.
Undo that indexing and swap the low bits on both layers to compare
with the reference table. This gives the order 3,1,2,0,4,6,5
for the seven reference masses. The independent rational audit
uses the twenty coordinate bins of #8280 to check that conversion.
