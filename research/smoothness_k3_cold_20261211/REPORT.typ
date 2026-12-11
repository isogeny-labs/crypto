#set document(title: "Cold height-six section search on the original K3")
#set page(paper: "a4", margin: (x: 1.7cm, y: 1.55cm), numbering: "1")
#set text(font: "Libertinus Serif", size: 11pt, fill: rgb("263847"))
#set par(leading: 0.57em)
#show heading.where(level: 1): set text(size: 15pt, fill: rgb("236c85"))
#show link: set text(fill: rgb("236c85"))
#let result = json("records/summary.json")
#let timeouts = result.arms.filter(row => row.exit_code == 124).len()

#text(size: 23pt, weight: "bold")[Cold height-six section search on the original K3]

#text(size: 10pt)[11 December 2026 · #link("https://github.com/isogeny-labs/crypto/pull/7803")[crypto \#7803] · #raw("[pcc:unverified]")]

= A reconstructed section from coordinates

For target $(740,786)$ over F₁₀₂₁, the geometric control selected a unique section from the 256 exact height-six classes of the known rank-nine subgroup. It reconstructed $X,Y,Z$ in the original pencil after selecting the class. Its denominator is $1+880s$. Native polynomial replay passed, and Singular evaluated the order-ten pivot equations to zero on the reconstructed solution. The point $(0,370)$ lies outside the known planted image through height six. #raw("[pcc:unverified]")

= Unrestricted polynomial search

The direct equations and all three last-coefficient charts used only the model and target. A second presentation substituted five low ordinate coefficients. The last two runs enforced exact height by adjoining an inverse of the homogeneous primitivity resultant. #timeouts of #result.arms.len() runs reached their wall limit. See the raw solver output and replay records for the outcome of each arm. #raw("[pcc:unverified]")

#include "matrices-content.typ"

= Why the exact-height guard matters

The positive target also lies in the height-four image. Multiplying that section's numerator coordinates by $Z^2$ and $Z^3$ creates a family of solutions to the raw coefficient equations for arbitrary $Z=1+z s$. The added inverse excludes these padded sections. Its polynomial is $rho = sum_(i=0)^6 (-1)^i X_i z^(6-i)$. At $z=0$ this is $X_6$, so the same test handles the pole at infinity. The bounded solver runs are evidence about these formulations and this resource budget. #raw("[pcc:unverified]")

#link("https://github.com/isogeny-labs/crypto/pull/7004")[Original rank-nine K3] · #link("https://github.com/isogeny-labs/crypto/pull/7800")[Short model and height-six control] · #link("https://msolve.lip6.fr/")[msolve documentation]
