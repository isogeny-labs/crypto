import sys, json, random, statistics, itertools
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_census import *
P=4093
CELLS='/tmp/claude-0/s/445972754893/scratchpad/validator_six/src_head/research/prime_pdp_six_leads_20261214/cells/'
prod=json.load(open(CELLS+'l6_quotient_p4093.json'))
def jinv(a,b,p=P): return 1728*4*pow(a,3,p)*pow((4*pow(a,3,p)+27*b*b)%p,-1,p)%p if a%p else 0
def phi2(X,Y,p=P):
    return (pow(X,3,p)+pow(Y,3,p)-X*X*Y*Y+1488*(X*X*Y+X*Y*Y)-162000*(X*X+Y*Y)+40773375*X*Y+8748000000*(X+Y)-157464000000000)%p
def points(a,b,p=P):
    sq=squares(p); return [(x,y) for x,ys in curve_points_by_x(p,a,b,sq,p) for y in ys]
# my own Velu (re-derived from the textbook statement for a 2-torsion kernel point (x0,0)):
def velu(a,b,x0,p=P):
    t=(3*x0*x0+a)%p            # f'(x0)
    w=x0*t%p
    return (a-5*t)%p,(b-7*w)%p,t
def phi(q,x0,t,p=P):
    if q is None: return None
    x,y=q
    if x==x0: return None
    d=pow(x-x0,-1,p)
    return ((x+t*d)%p, y*(1-t*d*d)%p)
rows=[]
cur=panel(P,8)+[(3493,1541)]
rnd=random.Random(99)
out=[]
for i,(a,b) in enumerate(cur):
    label='panel%d'%i if i<8 else 'fixture'
    roots=[x for x in range(P) if (x**3+a*x+b)%P==0]
    rec=dict(label=label,a=a,b=b,two_torsion_roots=roots)
    if not roots:
        rec['applicable']=False; out.append(rec); print(rec); continue
    rec['applicable']=True
    sq=squares(P)
    res_per_root=[]
    for x0 in roots:
        a2,b2,t=velu(a,b,x0)
        pts=points(a,b); pts2=points(a2,b2)
        ok_nonsing=nonsingular(P,a2,b2)
        bad_map=0; kernel=[]
        for q in pts:
            r=phi(q,x0,t)
            if r is None: kernel.append(q); continue
            if (r[1]*r[1]-(r[0]**3+a2*r[0]+b2))%P: bad_map+=1
        hom_bad=0
        for _ in range(30000):
            u,v=rnd.choice(pts),rnd.choice(pts)
            l=phi(add(P,a,u,v),x0,t); r=add(P,a2,phi(u,x0,t),phi(v,x0,t))
            if l!=r: hom_bad+=1
        # also: u+T for all u: phi(u+T)==phi(u)
        T=(x0,0); trans_bad=sum(1 for u in pts if phi(add(P,a,u,T),x0,t)!=phi(u,x0,t))
        j1,j2=jinv(a,b),jinv(a2,b2)
        res_per_root.append(dict(x0=x0,a2=a2,b2=b2,nonsingular=ok_nonsing,not_on_E2=bad_map,kernel_affine=kernel,
                                 homomorphism_failures_of_30000=hom_bad,translation_by_T_failures=trans_bad,
                                 order_E=len(pts)+1,order_E2=len(pts2)+1,orders_equal=(len(pts)==len(pts2)),
                                 j_E=j1,j_E2=j2,phi2_residue=phi2(j1,j2),is_phi2_root=(phi2(j1,j2)==0)))
    rec['per_root']=res_per_root
    # producer's chosen root = first root
    x0=roots[0]; a2,b2,t=velu(a,b,x0)
    pr=[r for r in prod['rows'] if (r['a'],r['b'])==(a,b)][0]
    rec['producer_quotient_matches_mine']=(pr['quotient_a'],pr['quotient_b'],pr['T_x'])==(a2,b2,x0)
    # my census of E and E'
    n1,r1=scan(P,a,b,120,sq); n2,r2=scan(P,a2,b2,120,sq)
    bb=boundary(r1,10,120); bq=boundary(r2,10,120)
    nd1={B:nd for B,fb,nd in r1}; nd2={B:nd for B,fb,nd in r2}
    rec.update(my_base_boundary=bb,my_quot_boundary=bq,producer_base_boundary=pr['base_boundary'],producer_quot_boundary=pr['quot_boundary'],
               base_nd_at_base_boundary=nd1[bb],quot_nd_at_base_boundary=nd2[bb],
               producer_base_nd=pr['base_nondecomposable_at_base_boundary'] if 'base_nondecomposable_at_base_boundary' in pr else pr['base_nondec_at_base_boundary'],
               producer_quot_nd=pr['quot_nondec_at_base_boundary'],
               boundaries_match_producer=(bb==pr['base_boundary'] and bq==pr['quot_boundary']),
               nd_by_B_match_producer=all(nd1[int(k)]==v for k,v in pr['base_nondec_by_B'].items()) and all(nd2[int(k)]==v for k,v in pr['quot_nondec_by_B'].items()),
               quot_first_zero=min((B for B,nd in nd2.items() if nd==0),default=None))
    alt=[]
    for x0b in roots:
        a2b,b2b,_=velu(a,b,x0b); n2b,r2b=scan(P,a2b,b2b,120,sq); alt.append((x0b,boundary(r2b,10,120)))
    rec['quotient_boundary_by_kernel']=alt
    out.append(rec)
    print(label,a,b,'roots',roots,'E\'=',(a2,b2),'bb',bb,'bq',bq,'prod',pr['base_boundary'],pr['quot_boundary'],'match',rec['boundaries_match_producer'],rec['nd_by_B_match_producer'],flush=True)
    for r in res_per_root: print('   root',r['x0'],{k:r[k] for k in ('nonsingular','not_on_E2','kernel_affine','homomorphism_failures_of_30000','translation_by_T_failures','orders_equal','is_phi2_root')},flush=True)
app=[o for o in out[:8] if o['applicable']]
within3=sum(1 for o in app if abs(o['my_base_boundary']-o['my_quot_boundary'])<=3)
higher=sum(1 for o in app if o['my_quot_boundary']>o['my_base_boundary']); lower=sum(1 for o in app if o['my_quot_boundary']<o['my_base_boundary'])
equal=len(app)-higher-lower
qlower=sum(1 for o in app if o['quot_nd_at_base_boundary']<o['base_nd_at_base_boundary'])
summ=dict(applicable_panel=len(app),NA=[o['label'] for o in out[:8] if not o['applicable']],P6a_within3=within3,quot_higher=higher,quot_lower=lower,equal=equal,
          P6b_quot_lower=qlower,P6b_not_lower=len(app)-qlower,
          diffs=[(o['label'],o['my_base_boundary'],o['my_quot_boundary'],o['my_quot_boundary']-o['my_base_boundary']) for o in app],
          nd_at_base_boundary=[(o['label'],o['base_nd_at_base_boundary'],o['quot_nd_at_base_boundary']) for o in app])
# base rate for the P6a band under curve-to-curve variation: |dB|<=3 among ALL pairs of distinct panel curves' base boundaries
bs=[72,63,50,40,61,60,49,58]  # base boundaries of all 8 panel curves from my L1 census (panel1 is the N/A curve)
pairs=list(itertools.combinations(bs,2))
summ['panel_curve_pair_base_rate_within3']=(sum(1 for a,b in pairs if abs(a-b)<=3),len(pairs))
fix=out[8]; summ['fixture']=dict(my_base_boundary=fix['my_base_boundary'],my_quot_boundary=fix['my_quot_boundary'])
print(json.dumps(summ,indent=1))
json.dump(dict(summary=summ,rows=out),open('/tmp/claude-0/s/445972754893/scratchpad/validator_six/l6_mine.json','w'),indent=1)
