#let run = sys.inputs.at("mode", default:"results") == "run"
#let teal = rgb("#006960")
#let navy = rgb("#193853")
#let shade = rgb("#eaf4f3")
#set page(paper:"a4",margin:(x:18mm,y:16mm),footer:[
  #set text(size:9pt,fill:teal)
  Isogeny Labs · Synthetic plane pencils · PR 7831 #h(1fr) 20261211T2106Z
])
#set text(font:"Libertinus Serif",size:10.8pt,fill:navy)
#set par(leading:0.55em)
#let head(t) = block(above:10pt,below:4pt,text(size:14pt,weight:"bold",fill:teal,t))
#let src = "https://github.com/isogeny-labs/crypto/blob/9f65112c0be0c970000e3cf32dcce471107af823/research/pencil_rank_gap_20261211/"
#let ref(path,t) = link(src+path,text(fill:teal,underline(t)))
#let data = csv("holdout-totals.csv",row-type:dictionary)
#let num(n) = if n < 1000 {str(n)} else {num(calc.quo(n,1000))+","+str(1000+calc.rem(n,1000)).slice(1)}
#let row(key,arm) = data.find(x=>x.case==key and x.policy==arm)
#let cost(key,arm) = int(row(key,arm).total)
#let chart(key,label) = {
  let bar(arm,color) = block(width:100%,height:11pt,fill:rgb("#eef2f5"))[
    #rect(fill:color,width:100% * cost(key,arm)/30000,height:11pt)
  ]
  grid(columns:(86pt,51pt,1fr,58pt),rows:(13pt,13pt),align:(left,left,left,right),gutter:2pt,
    grid.cell(rowspan:2,align:left+horizon,strong(label)),[Given],bar("given",navy),num(cost(key,"given")),
    [Center],bar("center",teal),num(cost(key,"center")))
}
#text(size:10pt,weight:"bold",fill:teal)[COMPUTATIONAL ALGEBRA    /    11 DECEMBER 2026    /    #if run [RUN LOG] else [RESULTS]]
#v(6pt)
#text(size:22pt,weight:"bold",if run [Hilbert ranks on 19 frozen inputs] else [When centering helps and when it costs more])
#v(4pt)
#if run [
Development began at 21:06:07 UTC and holdout at 21:06:24 UTC. The #ref("PROTOCOL.md")[protocol] fixed 12 development inputs and 7 holdouts. The #ref("verify.rs")[producer] processed each admitted input in three frames. The #ref("check.rs")[checker] replayed the development ledger before the holdout began. All four processes exited successfully.
] else [
On all nine grids, centering reduced field work. On all nine admitted controls it increased field work. Every comparison starts with the same pair of forms, including the cost of discovering and checking the coordinate change. Each pair counts once.
]
#head[Degree 6 holdouts · field operations per input]
#chart("grid-6-13-0")[Grid · $p=13$]
#v(5pt)
#chart("lines-6-17-0")[Lines · $p=17$]
#v(5pt)
#chart("dense-6-23-701")[Dense · $p=23$]
#v(3pt)
#text(size:9.5pt)[Linear bars from 0 to 30,000. Each addition, subtraction, multiplication or inversion counts once. Compare within each pair. Fields differ across pairs. Source: #ref("holdout-totals.csv")[holdout totals].]
#if run [
#head[Execution and records]
Shared Linux x86-64 host, Intel Xeon Platinum 8573C, single thread pinned to logical CPU 0. Rust 1.100.1, edition 2021. No dedicated host or timing comparison. The user granted a local checkpoint exception for this study only after the S3 upload failed. No cloud compute was purchased.

#block(fill:shade,inset:7pt,width:100%)[
#set text(size:8.4pt)
```sh
out=/workspace/scratch
rustc --edition 2021 -Dwarnings -O verify.rs -o "$out/producer-7831"
rustc --edition 2021 -Dwarnings -O check.rs -o "$out/checker-7831"
# Set c=development first. After inspection, set c=holdout and repeat.
timeout 120s taskset -c 0 "$out/producer-7831" "$c" > "$c.csv" 2> "$c.txt"
timeout 120s taskset -c 0 "$out/checker-7831" "$c" \
  > "$c-totals.csv" 2> "$c-review.txt"
```
]
#table(columns:(1.1fr,1fr,1fr,1fr,1fr),align:(left,right,right,right,right),stroke:none,inset:4pt,fill:(x,y)=>if y==0 {shade},
  [Cohort],[Admitted],[Ledger rows],[Bad maps caught],[Peak RSS],
  ref("development.csv")[Development],[11 / 12],[402],[6 / 6],[2,036 KiB],
  ref("holdout.csv")[Holdout],[7 / 7],[318],[3 / 3],[2,652 KiB])
Peak RSS covers the producer process. Logical rank storage reached 192,780 field slots. The checker matched the ledger using unnormalized sparse rows to reconstruct dense field costs. Both implementations share an author. The checker adds no independent samples.

#head[Exceptions and interpretation]
The #ref("development.txt")[development log] records a deficient base certificate for dense-5-17-401 (152 of 153). Its smoothness certificate reached 66 of 66. The #ref("development-review.txt")[review] retained the exclusion without replacement. The #ref("holdout.txt")[holdout log] has no exclusion. #ref("holdout-review.txt")[Holdout review stderr] is empty.

Counts are deterministic for these inputs. No sampling interval applies. Coordinate changes raised the field total on all four line and five admitted dense controls. The totals exclude instance certification, rational witness enumeration and checker replay. See the #ref("development-totals.csv")[development totals] and #ref("holdout-totals.csv")[holdout totals] for the separate test counts and all three arms.
] else [
#head[The largest grid · degree 18 over the field of order 23]
#table(columns:(1fr,1.3fr,1.3fr,1fr,1.4fr,1.1fr),align:(left,right,right,right,right,right),stroke:none,inset:4pt,fill:(x,y)=>if y==0 {shade},
  [Frame],[Add / sub],[Multiply],[Invert],[*Field total*],[Tests],
  ..data.filter(r=>r.case=="grid-18-23-0").map(r=>(r.policy,num(int(r.add)),num(int(r.mul)),num(int(r.inv)),strong(num(int(r.total))),num(int(r.tests)))).flatten())
The given frame required *67.80 times* as many field operations as the centered frame. The latter includes 18,246 setup operations. Zero and equality tests rose by 315,275. Each frame reached 192,780 logical rank slots. These counts cannot predict elapsed time.

#head[How to diagnose a presentation effect]
+ *Transport the witnesses.* Map the points and parameters back before comparing them. Rational base points and singular incidences agreed. Omitting the parameter map failed on all nine grids, with a discrepancy at $[0:1]$ and $[1:-1:0]$.
+ *Compare graded dimensions, then pivots.* All 18 admitted cases kept the same Hilbert function. Centering changed pivot sets in every tested degree from $d$ through $2d-2$ on every grid. Rebasing preserved every pivot set, yet the dense degree 6 control fell from 27,899 to 24,399 operations after rebasing.
+ *Check the mechanism.* Every grid met the #ref("gap.pdf")[predicted] first-block hit count and centered cost. The dense algorithm has a sharp quadratic worst-case ratio. The symmetry of this family limits extrapolation to other inputs or algorithms.

#head[Evidence and limits]
The #ref("check.rs")[checker] matched 720 rows. One of 19 frozen inputs lacked a full base certificate and remains inconclusive. #ref("development-totals.csv")[Development] and #ref("holdout-totals.csv")[holdout] counts are deterministic. No population estimate or single-target complexity conclusion follows. The #ref("PROTOCOL.md")[protocol] separates the input-to-output field metric from admission and witness checks.
]
