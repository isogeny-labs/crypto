import sys, json, subprocess, random, os, re, time
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_census import *
T='/tmp/claude-0/s/445972754893/scratchpad/validator_six/src_head/research/prime_pdp_six_leads_20261214/tool/target/release/pdp-six-leads'
S='/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical'
W='/tmp/claude-0/s/445972754893/scratchpad/validator_six/l4x/'
os.makedirs(W,exist_ok=True)
def emit(p,a,b,B,q,arm,tag):
    cmd=[T,'emit',str(p),str(a),str(b),str(B),str(q[0]),str(q[1]),'cs','foldc',W+tag+'.cnf']+(['projective'] if arm=='projective' else [])
    d=json.loads(subprocess.run(cmd,capture_output=True,text=True,check=True).stdout); return d
def solve(tag,cap=300):
    r=subprocess.run(['nice',S,'--binary=false','-t',str(cap),'-q',W+tag+'.cnf'],capture_output=True,text=True)
    v=[l for l in r.stdout.splitlines() if l.startswith('s ')]
    model=[]
    for l in r.stdout.splitlines():
        if l.startswith('v '): model+= [int(z) for z in l[2:].split() if z!='0']
    return (v[0] if v else 'UNKNOWN'), set(model)
def decode(model,word):
    # try LSB-first
    return sum((1<<i) for i,l in enumerate(word) if (l>0 and l in model) or (l<0 and -l not in model))
def check_witness(p,a,b,B,q,model,vj):
    pts=[]
    for k in range(3):
        x=decode(model,vj['x'][k]); y=decode(model,vj['y'][k]); pts.append((x,y))
    ok_fb=all(x<B and (y*y-(x**3+a*x+b))%p==0 for x,y in pts)
    ordered=pts[0][0]<pts[1][0]<pts[2][0]
    s=add(p,a,add(p,a,pts[0],pts[1]),pts[2])
    return ok_fb and ordered and s==tuple(q), pts
def run_cell(p,a,b,B,q,census_plain,census_enc,sq):
    out={'target':q}
    for arm in ('slope','projective'):
        tag=f'{p}_{B}_{q[0]}_{q[1]}_{arm}'
        d=emit(p,a,b,B,q,arm,tag); t0=time.time(); v,model=solve(tag); dt=time.time()-t0
        rec=dict(clauses=d['clauses'],verdict=v,t=round(dt,2))
        if v=='s SATISFIABLE':
            vj=json.load(open(W+tag+'.cnf.vars.json')); ok,pts=check_witness(p,a,b,B,q,model,vj); rec['witness_ok']=ok; rec['witness']=pts
        out[arm]=rec
        for ext in ('.cnf','.cnf.vars.json'):
            try: os.remove(W+tag+ext)
            except FileNotFoundError: pass
    out['census_plain']='SAT' if q in census_plain else 'UNSAT'
    out['encoder_predicate']='SAT' if q in census_enc else 'UNSAT'
    return out
def covered_sets(p,a,b,B):
    cp=set(); ce=set()
    # use scan machinery but return covered sets: recompute directly via incremental builder
    sq=squares(p); byx=curve_points_by_x(p,a,b,sq,p)
    S=[]; prev=[]
    for Bc in range(1,B+1):
        x=Bc-1; ys=byx[x][1]; new=[(x,y) for y in ys]
        for R in new:
            for s in S:
                t=add(p,a,s,R)
                if t is not None:
                    cp.add(t)
                    if t[0]!=R[0]: ce.add(t)
        for R in new:
            for P in prev: S.append(add(p,a,P,R))
        prev.extend(new)
    return cp,ce
if __name__=='__main__':
    which=sys.argv[1]
    results=[]
    if which=='p61':
        # exhaustive: every affine target at p=61, B=12, on the curve Item C used (read from its record)
        p,a,b,B=61,*[int(z) for z in sys.argv[2:4]],12
        cp,ce=covered_sets(p,a,b,B); sq=squares(p)
        pts=[(x,y) for x,ys in curve_points_by_x(p,a,b,sq,p) for y in ys]
        print('p61 curve',a,b,'affine pts',len(pts),'plain-ND',sum(1 for q in pts if q not in cp),'encoder-UNSAT',sum(1 for q in pts if q not in ce),flush=True)
        wrong=[q for q in pts if q in cp and q not in ce]; print('wrongly refuted by the over-constraint (decomposable but encoder-UNSAT):',wrong,flush=True)
        for q in pts:
            results.append(run_cell(p,a,b,B,q,cp,ce,sq))
    elif which=='f4093':
        p,a,b,B=4093,3493,1541,20
        cp,ce=covered_sets(p,a,b,B); sq=squares(p)
        pts=[(x,y) for x,ys in curve_points_by_x(p,a,b,sq,p) for y in ys]
        random.seed(4093)
        nd_hi=[q for q in pts if q not in cp and q[0]>=B]; nd_lo=[q for q in pts if q not in cp and q[0]<B]
        sat_hi=[q for q in pts if q in cp and q[0]>=B]; sat_lo=[q for q in pts if q in cp and q[0]<B]
        sel=random.sample(nd_hi,5)+nd_lo[:3]+random.sample(sat_hi,6)+sat_lo[:3]
        print('selected',len(sel),flush=True)
        for q in sel: results.append(run_cell(p,a,b,B,q,cp,ce,sq)); print(results[-1],flush=True)
    bad=[r for r in results if not (r['slope']['verdict'].replace('s ','')[:5]==('SATIS' if r['encoder_predicate']=='SAT' else 'UNSAT') and r['projective']['verdict'].replace('s ','')[:5]==('SATIS' if r['encoder_predicate']=='SAT' else 'UNSAT'))]
    badplain=[r['target'] for r in results if r['census_plain']!=r['encoder_predicate']]
    wit=[r for r in results for arm in ('slope','projective') if r[arm].get('verdict')=='s SATISFIABLE' and not r[arm].get('witness_ok')]
    summ=dict(cells=len(results),disagree_with_encoder_predicate=[r['target'] for r in bad],cells_where_plain_census_differs_from_encoder_predicate=badplain,
              sat_cells=sum(1 for r in results if r['encoder_predicate']=='SAT'),witness_failures=len(wit))
    print(json.dumps(summ),flush=True)
    json.dump(dict(summary=summ,results=results),open(W+f'../l4x_{which}.json','w'),indent=1)
