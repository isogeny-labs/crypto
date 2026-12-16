#!/usr/bin/env python3
"""Summarise the pdp-cold-unit-resolution cells (analysis glue only; every
number comes from the Rust instrument). Writes records/SUMMARY.{json,md}."""
import glob, json, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PRED_RUNS = os.path.join(os.path.dirname(ROOT), 'prime_pdp_cold_scaling_bigger_20261212',
                         'native', 'runs')
# Provenance is judged against the predecessor's CURRENT revision, rev2
# ("T-611 Item A: BTreeMap r_seen in lazy_both_query"), which is the merged
# code this study's baseline arms reach through the path dependency. rev1 is
# kept only to name which revision the committed arms actually reproduce: it
# was superseded by commit 7d86572213, 2026-12-13 01:50 UTC, 51 minutes before
# this study's own protocol freeze (07eac45b7c, 02:41 UTC). Pinning rev1 here
# was the defect corrected on 2026-12-16; see PROTOCOL_AMENDMENTS.md.
PRED_REVISION = 'rev2'
PRED = os.path.join(PRED_RUNS, 'raw-result-rev2.json')
PRED_SUPERSEDED = os.path.join(PRED_RUNS, 'raw-result-rev1.json')
MERGED = [0, 2, 4, 6]          # arms as published by the predecessor
CHARGED = [1, 3, 5, 7]         # their charged twins
PAIRS = list(zip(MERGED, CHARGED))

N_ARMS = 8
N_PRED_ARMS = 4
REQUIRED_CELL_KEYS = ('p', 'mult', 'b', 'arms', 'split_states', 'per_target',
                      'median_query_adds', 'median_query_glc', 'median_query_pc',
                      'identity_ok', 'invariance_ok', 'parity_ok')


def check_provenance(cell, pred_cell):
    """Every way this can fail is named. Returns a list of problems, empty when
    the cell genuinely reproduces the predecessor's published one."""
    problems = []
    if pred_cell is None:
        return ['no predecessor cell for this (p, mult, label): provenance unverified']
    for k in REQUIRED_CELL_KEYS:
        if k not in cell:
            problems.append(f'cell is missing the key {k}')
    if problems:
        return problems
    if len(cell['arms']) != N_ARMS:
        problems.append(f"cell declares {len(cell['arms'])} arms, expected {N_ARMS}")
    mine, theirs = cell['per_target'], pred_cell.get('per_target') or []
    if not mine:
        problems.append('this study\'s panel is empty')
    if not theirs:
        problems.append('the predecessor panel is empty')
    if len(mine) != len(theirs):
        problems.append(f'panel lengths differ: {len(mine)} against {len(theirs)}')
    if problems:
        return problems
    for k in ('median_query_adds', 'median_query_glc', 'median_query_pc'):
        if len(cell[k]) != N_ARMS or len(pred_cell[k]) != N_PRED_ARMS:
            problems.append(f'{k} has the wrong length')
            continue
        if [cell[k][i] for i in MERGED] != pred_cell[k]:
            problems.append(f'{k} differs from the predecessor')
    for i, (a, b) in enumerate(zip(mine, theirs)):
        if a.get('input_hash') != b.get('input_hash'):
            problems.append(f'target {i}: input hash differs, so the panels are not the same targets')
            break
        if len(a.get('arms') or []) != N_ARMS:
            problems.append(f'target {i}: {len(a.get("arms") or [])} arm rows, expected {N_ARMS}')
            break
        if len(b.get('arms') or []) != N_PRED_ARMS:
            problems.append(f'target {i}: predecessor has {len(b.get("arms") or [])} arm rows, expected {N_PRED_ARMS}')
            break
        for mi, pi in zip(MERGED, range(N_PRED_ARMS)):
            if a['arms'][mi]['wit_hash'] != b['arms'][pi]['wit_hash']:
                problems.append(f'target {i}: witness hash differs on merged arm {mi}')
                break
            if a['arms'][mi]['adds'] != b['arms'][pi]['adds'] or a['arms'][mi]['glc'] != b['arms'][pi]['glc']:
                problems.append(f'target {i}: arithmetic differs on merged arm {mi}')
                break
        if problems:
            break
    return problems


cells = []
for f in sorted(glob.glob(os.path.join(ROOT, 'records', 'cell_*.json'))):
    d = json.load(open(f))
    for c in d['cells']:
        c['_file'] = os.path.basename(f)
        c['_label'] = d['label']
        cells.append(c)

def load_pred(path):
    d = {}
    if os.path.exists(path):
        for p in json.load(open(path))['passes']:
            d[(p['p'], p['mult'], p['label'])] = p['cell']
    return d


pred = load_pred(PRED)
pred_superseded = load_pred(PRED_SUPERSEDED)

out = {'cells': [], 'p1_identity': True, 'p2_invariance': True, 'parity': True,
       'verified': True, 'provenance': [], 'p3': [], 'p4': [], 'p5': [],
       'predecessor_revision_pinned': PRED_REVISION, 'p3_vs_merged': []}
rows, prov_rows = [], []
for c in cells:
    arms = c['arms']
    if not c['identity_ok']:
        out['p1_identity'] = False
    if not c['invariance_ok']:
        out['p2_invariance'] = False
    if not c['parity_ok']:
        out['parity'] = False
    if not c['all_witnesses_verified']:
        out['verified'] = False
    # provenance: merged arms must equal the predecessor's published cell.
    # Strict by construction (owner review 2026-12-12): a missing predecessor
    # cell, an empty or short panel, a mismatched or reordered input hash, and
    # a wrong arm count are each an explicit failure, never a silent pass. The
    # earlier nested zip accepted all four.
    key = (c['p'], c['mult'], 'primary' if c['_label'] in ('primary', 'dp-cell') else c['_label'])
    pc_ = pred.get(key) or pred.get((c['p'], c['mult'], 'primary-dp'))
    problems = check_provenance(c, pc_)
    # Which revision do the committed baseline arms actually reproduce? Judged
    # against rev2 (merged); rev1 is consulted only to name the alternative.
    old_ = pred_superseded.get(key) or pred_superseded.get((c['p'], c['mult'], 'primary-dp'))
    reproduces = PRED_REVISION if not problems else (
        'rev1 (superseded)' if not check_provenance(c, old_) else 'neither')
    out['provenance'].append({'p': c['p'], 'mult': c['mult'], 'label': c['_label'],
                              'ok': not problems, 'problems': problems,
                              'judged_against': PRED_REVISION,
                              'reproduces_revision': reproduces})
    prov_rows.append((c['p'], c['mult'], c['_label'], not problems, reproduces,
                      '; '.join(problems) if problems else 'none'))
    # P3 against the MERGED predecessor arm, not the pre-fix scan: rev2's
    # both-lazy median query comparisons against this study's charged twin.
    if pc_ is not None and len(pc_.get('median_query_pc') or []) == N_PRED_ARMS:
        merged_pc = pc_['median_query_pc'][MERGED.index(6)]
        ch_ = c['median_query_pc'][7]
        out['p3_vs_merged'].append({
            'p': c['p'], 'mult': c['mult'], 'label': c['_label'],
            'merged_pc': merged_pc, 'charged_pc': ch_,
            'factor': (ch_ / merged_pc) if merged_pc else None})
    # P3: the scan arm's comparisons against its charged twin
    s, ch = c['median_query_pc'][6], c['median_query_pc'][7]
    out['p3'].append({'p': c['p'], 'mult': c['mult'], 'label': c['_label'],
                      'scan_pc': s, 'charged_pc': ch,
                      'factor': (s / ch) if ch else None})
    # P4: membership priced on the arms that got it free
    for mi, ci in PAIRS[:3]:
        out['p4'].append({'p': c['p'], 'mult': c['mult'], 'label': c['_label'],
                          'arm': arms[mi], 'merged_pc': c['median_query_pc'][mi],
                          'charged_pc': c['median_query_pc'][ci],
                          'states': c['split_states']})
    # P5: do the three units agree among the commensurate arms?
    w = (c['winner_by_adds'], c['winner_by_glc'], c['winner_by_pc'])
    agree = len(set(w)) == 1
    gap = None
    if not agree:
        # the disagreement that matters: what the adds-unit winner costs in
        # the comparison unit, against what the comparison-unit winner costs
        tot = c['total_arm_pc']
        wa = arms.index(c['winner_by_adds'])
        wp = arms.index(c['winner_by_pc'])
        gap = {'unit': 'point comparisons', 'adds_winner': arms[wa], 'pc_winner': arms[wp],
               'adds_winner_pc': tot[wa], 'pc_winner_pc': tot[wp],
               'ratio': tot[wa] / tot[wp] if tot[wp] else None}
    out['p5'].append({'p': c['p'], 'mult': c['mult'], 'label': c['_label'],
                      'winners': w, 'units_agree': agree, 'residual_gap': gap})
    out['cells'].append({'p': c['p'], 'mult': c['mult'], 'label': c['_label'], 'b': c['b'],
                         'states': c['split_states'], 'density': c['densities'][0],
                         'winners': w,
                         'total_pc': {arms[i]: c['total_arm_pc'][i] for i in CHARGED},
                         'total_adds': {arms[i]: c['total_arm_adds'][i] for i in CHARGED}})
    rows.append(c)

# A/A: primary and aa cells at the same p/mult must be identical
aa = {}
for c in cells:
    if c['_label'] in ('primary', 'aa'):
        aa.setdefault((c['p'], c['mult']), {})[c['_label']] = c
out['aa'] = []
for k, v in sorted(aa.items()):
    if 'primary' in v and 'aa' in v:
        same = all(v['primary'][f] == v['aa'][f] for f in
                   ('median_query_adds', 'median_query_glc', 'median_query_pc', 'per_target'))
        out['aa'].append({'p': k[0], 'mult': k[1], 'identical': same})
out['aa_ok'] = all(x['identical'] for x in out['aa']) if out['aa'] else None
out['p3_holds'] = all((x['factor'] or 0) >= 100 for x in out['p3'])
out['p4_holds'] = all(x['charged_pc'] > x['merged_pc'] for x in out['p4'])
out['p5_holds'] = all(x['units_agree'] for x in out['p5'])
# A run with no provenance rows at all is not a pass: say so explicitly.
out['provenance_ok'] = (all(x['ok'] for x in out['provenance'])
                        if out['provenance'] else False)
out['provenance_cells_checked'] = len(out['provenance'])
out['provenance_revisions_reproduced'] = sorted(
    {x['reproduces_revision'] for x in out['provenance']})
# Does the charged arm beat the MERGED both-lazy in the comparison unit? It
# does not: the merged BTreeMap probe is charged as a table lookup, so the
# charged twin's priced probes are a rise, not a fall.
out['p3_vs_merged_holds'] = (all((x['factor'] or 0) < 1 for x in out['p3_vs_merged'])
                             if out['p3_vs_merged'] else None)

json.dump(out, open(os.path.join(ROOT, 'records', 'SUMMARY.json'), 'w'), indent=1)
with open(os.path.join(ROOT, 'records', 'SUMMARY.md'), 'w') as fh:
    fh.write('# Cross-unit resolution summary (generated by figures/analyze.py; every number [pcc:unverified])\n\n')
    fh.write(f"P1 witness identity: {'holds' if out['p1_identity'] else 'FAILS'}  |  "
             f"P2 arithmetic invariance: {'holds' if out['p2_invariance'] else 'FAILS'}  |  "
             f"parity: {'holds' if out['parity'] else 'FAILS'}  |  "
             f"all witnesses verified: {out['verified']}  |  A/A identical: {out['aa_ok']}\n\n")
    fh.write(f"P3 (scan vs charged, >= 100x): {'holds' if out['p3_holds'] else 'FAILS'}  |  "
             f"P4 (membership priced): {'holds' if out['p4_holds'] else 'FAILS'}  |  "
             f"P5 (units agree): {'holds' if out['p5_holds'] else 'FAILS'}\n\n")
    fh.write(f"Provenance (merged arms reproduce PR #7923's **{PRED_REVISION}** cells, the current "
             f"revision): {out['provenance_ok']} over {out['provenance_cells_checked']} cells "
             f"checked; revisions actually reproduced: "
             f"{', '.join(out['provenance_revisions_reproduced'])}\n\n")
    fh.write('| p | mult | label | reproduces rev2 | revision reproduced | problems |\n'
             '|---|---|---|---|---|---|\n')
    for p, m, l, ok, rev, why in prov_rows:
        fh.write(f'| {p} | {m} | {l} | {ok} | {rev} | {why} |\n')
    fh.write('\n## P3: the linear scan against the charged structure (median query, point comparisons)\n\n')
    fh.write('| p | mult | label | both_lazy_scan | both_lazy_charged | factor |\n|---|---|---|---|---|---|\n')
    for x in out['p3']:
        fh.write(f"| {x['p']} | {x['mult']} | {x['label']} | {x['scan_pc']:,} | {x['charged_pc']:,} | "
                 f"{x['factor']:.1f}x |\n")
    fh.write(f"\n## P3 against the MERGED both-lazy (predecessor {PRED_REVISION}, median query, "
             'point comparisons)\n\n')
    fh.write('The `both_lazy_scan` column above is the pre-fix linear scan. Against the merged '
             'code — a `BTreeMap` whose probes are charged as table lookups, not comparisons — '
             "the charged twin's priced probes are a **rise**, not a fall:\n\n")
    fh.write('| p | mult | label | merged (rev2) | both_lazy_charged | factor |\n'
             '|---|---|---|---|---|---|\n')
    for x in out['p3_vs_merged']:
        fh.write(f"| {x['p']} | {x['mult']} | {x['label']} | {x['merged_pc']:,} | "
                 f"{x['charged_pc']:,} | {x['factor']:.2f}x |\n")
    fh.write('\n## P4: membership that was priced at zero (median query, point comparisons)\n\n')
    fh.write('| p | mult | label | arm | as merged | charged | left-table states |\n|---|---|---|---|---|---|---|\n')
    for x in out['p4']:
        fh.write(f"| {x['p']} | {x['mult']} | {x['label']} | `{x['arm']}` | {x['merged_pc']:,} | "
                 f"{x['charged_pc']:,} | {x['states']:,} |\n")
    fh.write('\n## P5: winners under commensurate charging\n\n')
    fh.write('| p | mult | label | by adds | by group-law calls | by comparisons | units agree | residual |\n')
    fh.write('|---|---|---|---|---|---|---|---|\n')
    for x in out['p5']:
        g = x['residual_gap']
        res = (f"{g['adds_winner']} costs {g['ratio']:.2f}x the {g['pc_winner']} in comparisons"
               if g else '-')
        fh.write(f"| {x['p']} | {x['mult']} | {x['label']} | {x['winners'][0]} | {x['winners'][1]} | "
                 f"{x['winners'][2]} | {x['units_agree']} | {res} |\n")
print(json.dumps({k: out[k] for k in ('p1_identity', 'p2_invariance', 'parity', 'verified',
                                      'aa_ok', 'provenance_ok', 'p3_holds', 'p4_holds', 'p5_holds',
                                      'predecessor_revision_pinned',
                                      'provenance_revisions_reproduced',
                                      'p3_vs_merged_holds')}))
for x in out['p3_vs_merged']:
    print(' P3/merged', x['p'], x['mult'], x['label'],
          f"{x['merged_pc']:,} -> {x['charged_pc']:,}", f"{x['factor']:.2f}x")
for x in out['p3']:
    print(' P3', x['p'], x['mult'], x['label'], f"{x['scan_pc']:,} -> {x['charged_pc']:,}", f"{x['factor']:.0f}x")
for x in out['p5']:
    print(' P5', x['p'], x['mult'], x['label'], x['winners'], x['residual_gap'])
