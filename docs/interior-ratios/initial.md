# Detecting a gap before the last scale

Sort the seven positive marginals in decreasing order. Whenever
the first k sites span dimension three and k<7, the deletion
argument of #8450 already requires m_(k+1)>10⁻⁹ m_k. Indeed
retain the first k rows and columns on labels of mass at least
4·10⁻⁵ m_k. The relative row loss is at most 7(4·10⁻⁵+10⁻⁹)
and the relative label loss at most 7·10⁻⁹/(4·10⁻⁵).
Both are below .0003. This applies unconditionally at k=5,6.

There is a stronger estimate using the actual number of omitted
sites. On a directed label at most twice that many cells are
lost, and in a retained row at most k cells are exposed to
threshold deletion. Tune the threshold separately by rank.
The key remaining task is to avoid multiplying these losses
by restarting at each scale. A gap at the top four sites with
a coordinate face can instead use the fold bound directly.
