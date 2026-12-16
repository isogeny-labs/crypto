# Summary of findings (extension/constant)

- **Current paper's exact cost tuple:** `cost.tex` gives
  $T\le 2^{O(\sqrt n)}(Y^{10}+Y^6n^{d/2})$, i.e. $(A,v,R)=(6,1/2,10)$,
  not $R=12$ as in the Dec-15 roadmap. Both give $\sqrt{12}$ because
  $R\le 2A$.
- **$\sqrt{10}$ in the current model:** lowering $A$ from 6 to 5 alone
  suffices at $v=1/2$ (gives exactly $\sqrt{10}$ at $t=\sqrt{10}$).
  Exact frontier for $A=6-\delta,\ v=1/2-\varepsilon$:
  $\delta+12\varepsilon-2\delta\varepsilon\ge1$ (equivalently
  $Av\le5/2$). Under old $R=12$ the frontier is $5\delta+72\varepsilon\ge6$.
- **$c=3$:** old $R=12$ exact condition is $\delta+16\varepsilon\ge2$.
  Current $R=10$ exact condition is piecewise:
  $\delta+12\varepsilon-2\delta\varepsilon\ge3/2$ for $\delta\le1$, and
  $9\delta+100\varepsilon\ge14$ for $1<\delta<6$. Thus $(6,3/8,10)$ works;
  with $v=1/2$ the exact boundary is $A=40/9$ (not $A=4$);
  $(4,1/2,10)$ gives $5/\sqrt3<3$.
- **Existing notes:** none proves a general-input reduction of $A$ or $v$.
  `shell-cutoff.md` gives the sufficient condition $m_h\le B^{3/2+o}$
  (then frequency $Y^3$, $A=5$, and in the current $R=10$ model this is
  exactly $\sqrt{10}$), but only finite certificates, no asymptotic proof.
  `primitive-shells.md` obstructs the standard lattice/rearrangement route
  to $A=5$. `new-support.md` shortens axes but adds interval constraints
  ($v=1$), giving constant 4. `cubic-convolution.md`/`isolated-probes.md` are
  conditional on a missing cubic-phase sum algorithm. `common-energy.md`
  gives support short representations but not weights. `short-characters.md`
  gives candidate $c\le2$ for multiplicative characters / pairing cases, not
  general ECDLP.
- **Proved new special-case (Theorem 5.1):** using the computed odd
  prime-to-$p$ block $M$ of $\#E(\mathbb F_q)$ and
  $b=3+\lceil\log_2 M\rceil$ in place of $n$ in the search parameters gives
  $\log_2 T\le(\sqrt{12}+o(1))\sqrt{b\log_2 b}+O(\sqrt b+\log n)$.
  Hence $b\le(\gamma+o(1))n$ yields $c\le\sqrt{12\gamma}$:
  $\gamma=5/6\Rightarrow\sqrt{10}$, $3/4\Rightarrow3$,
  $1/2\Rightarrow\sqrt6$, $1/3\Rightarrow2$.  This is unconditional per
  input because $M$ is computable from Schoof's point count; it does not
  improve the uniform worst case (prime order $M\approx q$ gives $b\approx n$).
- **Verification:** `verify_cost.py` passes all symbolic/numeric checks
  (`PASS: ...`).
