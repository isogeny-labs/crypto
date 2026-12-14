import json, itertools, statistics, collections, random
W='/tmp/claude-0/s/445972754893/scratchpad/validator_six/cnf/'
tags=['5_1985','5_2108','6_1512','6_2581','11_1084','11_3009']
def read(path):
    cl=[]
    with open(path) as f:
        f.readline()
        for line in f:
            t=[int(z) for z in line.split()]
            if not t: continue
            assert t[-1]==0
            cl.append(tuple(sorted(t[:-1])))
    return cl
form={t:read(W+'l5_%s.cnf'%t) for t in tags}
core={t:read(W+'l5_%s.core'%t) for t in tags}
N=len(form[tags[0]])
assert all(len(form[t])==N for t in tags)
# core clauses as multiset of original-clause texts; map back to original indices by text (first-unused occurrence)
def core_idx(t):
    pos=collections.defaultdict(list)
    for i,c in enumerate(form[t]): pos[c].append(i)
    used=collections.Counter(); idx=set()
    for c in core[t]:
        k=used[c]; idx.add(pos[c][k]); used[c]+=1
    return idx
cidx={t:core_idx(t) for t in tags}
print('core sizes (clauses, by drat-trim -c):',{t:len(core[t]) for t in tags})
print('core sizes mapped to original indices:',{t:len(cidx[t]) for t in tags})
pairs=list(itertools.combinations(tags,2))
def ov_text(A,B):
    sa,sb=set(A),set(B); return len(sa&sb)/min(len(sa),len(sb))
def ov_idx(A,B): return len(A&B)/min(len(A),len(B))
res={}
res['core_overlap_text']={f'{a} vs {b}':round(ov_text(core[a],core[b]),4) for a,b in pairs}
res['core_overlap_index']={f'{a} vs {b}':round(ov_idx(cidx[a],cidx[b]),4) for a,b in pairs}
res['median_core_overlap_text']=round(statistics.median(res['core_overlap_text'].values()),4)
res['median_core_overlap_index']=round(statistics.median(res['core_overlap_index'].values()),4)
# formula overlap control (full formulas as clause-text sets)
fo={f'{a} vs {b}':ov_text(form[a],form[b]) for a,b in pairs}
res['formula_overlap_median']=round(statistics.median(fo.values()),4)
res['formula_overlap_min']=round(min(fo.values()),4)
res['core_over_formula_overlap']=round(res['median_core_overlap_text']/res['formula_overlap_median'],4)
# differing clauses between formulas
res['clauses_differing_between_formulas']={f'{a} vs {b}':len(set(form[a])^set(form[b])) for a,b in pairs[:5]}
# the mirror pairs (negation partners): 5_1985/5_2108, 6_1512/6_2581, 11_1084/11_3009
mir=[('5_1985','5_2108'),('6_1512','6_2581'),('11_1084','11_3009')]
res['mirror_pair_overlaps']=[res['core_overlap_text'][f'{a} vs {b}'] for a,b in mir]
nonm=[v for k,v in res['core_overlap_text'].items() if tuple(k.split(' vs ')) not in mir]
res['non_mirror_median']=round(statistics.median(nonm),4); res['non_mirror_n']=len(nonm)
res['median_excluding_mirror_pairs_as_one_each']=None
# random-core null: independent random subsets of the same sizes drawn from the formula; expected overlap/min
random.seed(7)
nulls=[]
for rep in range(200):
    S={t:set(random.sample(range(N),len(cidx[t]))) for t in tags}
    nulls.append(statistics.median(ov_idx(S[a],S[b]) for a,b in pairs))
res['random_subset_null_median_overlap']={'mean_of_200_medians':round(statistics.mean(nulls),4),'max_of_200':round(max(nulls),4),'min':round(min(nulls),4)}
res['core_fraction_of_formula']={t:round(len(cidx[t])/N,4) for t in tags}
# membership blocks (exact, by variable range): block k = clauses with max|var| <= last gate var of block k and > previous
bounds=[(0,3795),(3796,7590),(7591,11385)]
blk={}
for t in tags:
    blk[t]=[]
    for (lo,hi) in bounds:
        n=hi-lo+1; inc=sum(1 for i in range(lo,hi+1) if i in cidx[t])
        blk[t].append((n,inc,round(inc/n,4)))
res['membership_block_coverage_by_core']=blk
res['any_core_includes_a_whole_block']=any(inc==n for t in tags for (n,inc,f) in blk[t])
# also: the producer's per-cell proxy values (clauses touching the word's variables) recomputed
vj=json.load(open(W+'l5_5_1985.cnf.vars.json'))
def proxy(t):
    out=[]
    for s in range(3):
        vs=set(abs(z) for z in vj['x'][s]+vj['y'][s])
        touching=[i for i,c in enumerate(form[t]) if any(abs(l) in vs for l in c)]
        out.append((len(touching),sum(1 for i in touching if i in cidx[t])))
    return out
res['producer_proxy_recomputed_5_1985']=proxy('5_1985')
json.dump(res,open('/tmp/claude-0/s/445972754893/scratchpad/validator_six/l5_mine.json','w'),indent=1)
for k,v in res.items():
    if k in ('core_overlap_text','core_overlap_index','membership_block_coverage_by_core'): continue
    print(k,v)
print('membership_block_coverage_by_core 5_1985:',blk['5_1985'])
