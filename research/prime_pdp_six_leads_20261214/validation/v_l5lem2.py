import subprocess, os, itertools, statistics, json, re
S="/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical"; D="/tmp/claude-0/s/445972754893/scratchpad/bin/drat-trim"
W="/tmp/claude-0/s/445972754893/scratchpad/validator_six/cnf/"
def lemmas(cnf,seed,tag):
    drat=W+f'x_{tag}.drat'; lf=W+f'x_{tag}.lem'
    subprocess.run([S,'--binary=false','-q']+([f'--seed={seed}'] if seed else [])+[cnf,drat],capture_output=True)
    r=subprocess.run([D,cnf,drat,'-l',lf],capture_output=True)
    assert b's VERIFIED' in r.stdout
    cls=set()
    for line in open(lf):
        tk=line.split()
        if not tk or tk[0]=='d': continue
        cls.add(tuple(sorted(int(z) for z in tk if z!='0')))
    os.remove(drat); return cls
for t in ('5_1985','6_1512'):
    cnf=W+f'l5_{t}.cnf'
    runs=[lemmas(cnf,s,f'{t}_{s}') for s in (0,1,2)]
    ov=[len(a&b)/min(len(a),len(b)) for a,b in itertools.combinations(runs,2)]
    print('SAME formula',t,'seeds 0/1/2 core-lemma overlap:',[round(x,4) for x in ov],flush=True)
