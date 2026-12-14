import subprocess, os, itertools, statistics, json, re
S="/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical"; D="/tmp/claude-0/s/445972754893/scratchpad/bin/drat-trim"
W="/tmp/claude-0/s/445972754893/scratchpad/validator_six/cnf/"
tags=['5_1985','5_2108','6_1512','6_2581','11_1084','11_3009']
lem={}
for t in tags:
    cnf=W+f'l5_{t}.cnf'; drat=W+f'lem_{t}.drat'; lf=W+f'lem_{t}.lemmas'
    subprocess.run([S,'--binary=false','-q',cnf,drat],capture_output=True)
    r=subprocess.run([D,cnf,drat,'-l',lf],capture_output=True)
    txt=r.stdout.decode('latin1').replace('\r','\n')
    m=re.search(r'c (\d+) of (\d+) lemmas in core',txt)
    cls=set()
    for line in open(lf):
        tk=line.split()
        if not tk or tk[0]=='d': continue
        cls.add(tuple(sorted(int(z) for z in tk if z!='0')))
    lem[t]=cls
    print(t,'verified','s VERIFIED' in txt,'core lemmas reported',m.group(1) if m else None,'lemma-file clauses',len(cls),flush=True)
    os.remove(drat)
pairs=list(itertools.combinations(tags,2))
ov={f'{a} vs {b}':len(lem[a]&lem[b])/min(len(lem[a]),len(lem[b])) for a,b in pairs}
print('core-LEMMA overlap (|A&B|/min), median over 15 pairs:',round(statistics.median(ov.values()),4),'min',round(min(ov.values()),4),'max',round(max(ov.values()),4))
mir=[('5_1985','5_2108'),('6_1512','6_2581'),('11_1084','11_3009')]
print('mirror pairs:',[round(ov[f'{a} vs {b}'],4) for a,b in mir])
json.dump(ov,open(W+'../l5_lemma_overlap.json','w'),indent=1)
