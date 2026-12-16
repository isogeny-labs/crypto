# Center the heavy multipliers

In the notation of #8455 let r_i=h_i−F_i on the heavy face.
Then r_i=e_i/(1−U)²−Uh_i/(1−U) with nonnegative losses e_i.
By #8456 the sum of r_i is bounded above by (U/(1−U))².
For any nonnegative prices a choose c=max a_i. Subtracting
that constant and using only nonnegativity of each e_i gives

    Σ a_i r_i ≤ c (U/(1−U))² + U/(1−U) Σ (c−a_i) h_i.

The same proof for light rows gives an upper bound involving
the light aggregate deficit U(‖B‖²−1)/(1−U), obtained by summing
the exact light equations. In a dual box the effective prices
are the seven multipliers times their chart row normalizations.
The centered penalty can be bounded at common chart endpoints.
The test should first be run outside the #8323 window, where
the uncentered bound of #8455 already has small absolute size.
