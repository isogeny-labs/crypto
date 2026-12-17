# Exact support counts across all subset sizes

**DICKSON-ALL-SIZES-20261213 · 17 December 2026 · [One-page report](../reports/run-20261217T1756Z/report.pdf) · [Raw rows](rows.csv) · [Export](export.json)**

For one through four blocks the proposed formula matched both direct enumeration and reverse traversal at every subset size. Each block contains six signed labels in its own pair of coordinates. The measurement at a given size counts distinct nonzero integer vectors. The finite panel met the registered decision rule. Independent review remains open. [pcc:unverified]

| Blocks | Sizes | Count at the middle size | Sum of counts over sizes | Completed rows |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 0–6 | 12 | 48 | 3/3 |
| 2 | 0–12 | 288 | 1,752 | 3/3 |
| 3 | 0–18 | 5,994 | 48,798 | 3/3 |
| 4 | 0–24 | 119,952 | 1,225,488 | 3/3 |

The middle size is three times the block count. The final sum in each row adds the counts at all sizes for one method, so the same vector may contribute at multiple sizes. Reverse traversal shares the enumerator with the direct method. There is one exhaustive panel per method and no sampling interval. [pcc:unverified]

![Four-block direct counts by subset size. Sizes 11 to 13 each give 119,952 nonzero vectors.](../reports/run-20261217T1756Z/support.svg)

The plot uses the direct-t4 row. The [graph source](../reports/run-20261217T1756Z/support.awk) reads only recorded values. The [render script](../reports/run-20261217T1756Z/render.sh) uses awk, Inkscape and pdfLaTeX. The earlier coverage report describes different data. Its figures, the index-calculus scoreboard and the progress timeline stay unchanged because this panel measures formal counts only.

## Controls and evidence

- The [frozen analysis](analyze.awk) returned [AGREE](verdict.txt) and the [process](exit.txt) exited 0. The three methods agreed on 7 + 13 + 19 + 25 = 64 positions per method. Both endpoints are zero. The one-block count at size three is 12. Complements give equal counts. [pcc:unverified]
- Both schema copies matched. The pinned validator reported zero findings for the [protocol](protocol.json) and export with file checks. The exported values and identities match the CSV. A separate check of the [sum identity](CROSSCHECK.md) and the earlier [size 2–4 calibration](../data/bounds.csv) passed for each method. These last two checks supplement the original rule. [pcc:unverified]
- No random seeds, retries, exclusions, interruptions or missing rows. [Host](host.txt) and [build](build.txt) record Linux x86-64 and GCC 14.2. One local process, 512 MiB address-space limit and 180-second timeout. No measured performance, isolation rating or inference about a curve. The finite counts alone cannot prove the formula for arbitrary block counts.

## Storage and execution

The S3 admission attempt failed before data collection. The owner requested local storage and an upload to the lab artifact repository. A fresh clone of [the internal pre-run checkpoint](https://github.com/isogeny-labs/artifacts/tree/d13580bb196d536e9bf663ae799ba7e072fc45a2a64a968354fbdbf7860327d4/studies/20261213-dickson-horizontal-triples) matched all 70 local files. Its manifest SHA-256 is `2887e6ed09d03f532b5205db91805247d0e8563234d04d28c6b08495f0b636dc`. There is no S3 receipt.

This was a manual run of the [frozen study](https://github.com/isogeny-labs/crypto/tree/676ee43ce1f0cd1787abc4e92f1433db9b9d1548/research/dickson_horizontal_triples_20261213/all_sizes). The [draft execution spec](../../../experiments/specs/EXP-DICKSON-TRIPLES-001.yaml) and [original S3 launcher](run.sh) remain unchanged. The archived launcher differs by one line that checks the remote commit, file contents, resume record and all nine pinned hashes in place of S3 admission. Its SHA-256 is `3f7c09ce0fb78080a1d11e51c7c6f7daff612e722592c32a2efa8ddee6252706`. The checkpoint holds the actual launcher, gate and decision under `custody`. The compiler, execution, analysis, packaging and validation commands were unchanged.

## Review without another run

From the source root, run the following command. It verifies the completed files and checks that four damaged exports and a jointly corrupted positive control are rejected.

```sh
bash research/dickson_horizontal_triples_20261213/all_sizes/test-results.sh
```

For Claude, please check the gap cases in the [counting argument](PROTOCOL.md), the coordinate encoding in [support.cpp](support.cpp), the shared implementation of both traversal orders, and the difference between a size sum and a union. Check the transport change separately from the scientific inputs. Report the revision and any skipped checks. The original pre-run files retain their dated pending language.
