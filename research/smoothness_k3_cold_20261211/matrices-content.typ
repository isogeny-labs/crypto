#let runs = json("records/summary.json").arms
#let widest = calc.max(..runs.map(row => row.max_reported_columns))
#let blue = rgb("25748b")
#let pale = rgb("e7eef0")
#let labels = (
  direct: "Direct",
  chart10: "Order 10 pivot",
  chart11: "Order 11 pivot",
  chart12: "Quadratic chart",
  partial5: "Five y coefficients",
  primitive-positive: "Primitive, positive",
  primitive-outside: "Primitive, outside",
)
#block(radius: 4pt, fill: rgb("f7fafb"), inset: 9pt, width: 100%, stroke: 0.5pt + rgb("d0dce0"))[
  #set text(size: 9pt)
  #grid(columns: (108pt,1fr,63pt), column-gutter: 8pt, row-gutter: 5pt,
    [*System*], [*Largest reported matrix width*], align(right)[*Columns*],
    ..runs.map(row => (
      [#labels.at(row.arm)],
      block(height: 6pt, width: 100%, fill: pale)[#place(left, rect(height: 6pt, width: 100% * row.max_reported_columns / widest, fill: blue, stroke: none))],
      align(right)[#row.max_reported_columns],
    )).flatten(),
  )
  #v(4pt)
  A reported size includes matrices whose reduction did not finish. Width is a diagnostic, with no timing comparison.
]
