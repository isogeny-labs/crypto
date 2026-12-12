// Rust-only analysis of recorded largeprime cells; reads results.txt, writes no data itself.
use std::collections::HashMap;
use std::fmt::Write as _;

#[derive(Clone, Debug)]
struct Cell {
    ladder: String, curve: String, arm: String, status: String,
    n: u64, b: usize, seed: u64, targets: u64, cost: u64, rank: usize,
    residual_adds: u64, target_adds: u64, f_lookups: u64, lp_lookups: u64,
    full: u64, partials: u64, collisions: u64, distinct: usize,
    expected: f64, beta: f64, seconds: f64,
}
fn val<'a>(line: &'a str, key: &str) -> &'a str {
    line.split_whitespace().find_map(|s| s.strip_prefix(&(key.to_string() + "="))).unwrap_or("")
}
fn parse(line: &str) -> Cell {
    Cell {
        ladder: val(line,"ladder").into(), curve: val(line,"curve").into(),
        arm: val(line,"arm").into(), status: val(line,"status").into(),
        n: val(line,"N").parse().unwrap(), b: val(line,"B").parse().unwrap(),
        seed: val(line,"seed").parse().unwrap(), targets: val(line,"targets").parse().unwrap(),
        cost: val(line,"cost").parse().unwrap(), rank: val(line,"rank").parse().unwrap(),
        residual_adds: val(line,"residual_adds").parse().unwrap(),
        target_adds: val(line,"target_adds").parse().unwrap(),
        f_lookups: val(line,"F_lookups").parse().unwrap(),
        lp_lookups: val(line,"LP_lookups").parse().unwrap(),
        full: val(line,"full").parse().unwrap(), partials: val(line,"partials").parse().unwrap(),
        collisions: val(line,"collision_pairs").parse().unwrap(), distinct: val(line,"distinct").parse().unwrap(),
        expected: val(line,"expected_collision_pairs").parse().unwrap_or(0.0),
        beta: val(line,"beta").parse().unwrap(), seconds: val(line,"seconds").parse().unwrap(),
    }
}
struct Fit { n: usize, slope: f64, se: f64, lo: f64, hi: f64, intercept: f64, r2: f64 }
fn t95(df: usize) -> f64 {
    match df { 1=>12.706,2=>4.303,3=>3.182,4=>2.776,5=>2.571,6=>2.447,7=>2.365,8=>2.306,
        9=>2.262,10=>2.228,11=>2.201,12=>2.179,13=>2.160,14=>2.145,15=>2.131,16=>2.120,
        17=>2.110,18=>2.101,19=>2.093,20=>2.086,21=>2.080,22=>2.074,23=>2.069,24=>2.064,
        25=>2.060,26=>2.056,27=>2.052,28=>2.048,29=>2.045,30=>2.042,_=>1.96 }
}
fn fit(xs: &[f64], ys: &[f64]) -> Option<Fit> {
    let n=xs.len(); if n<3 || n!=ys.len() { return None; }
    let mx=xs.iter().sum::<f64>()/n as f64; let my=ys.iter().sum::<f64>()/n as f64;
    let sxx=xs.iter().map(|x|(x-mx).powi(2)).sum::<f64>(); if sxx==0.0{return None;}
    let slope=xs.iter().zip(ys).map(|(x,y)|(x-mx)*(y-my)).sum::<f64>()/sxx;
    let intercept=my-slope*mx;
    let sse=xs.iter().zip(ys).map(|(x,y)|(y-intercept-slope*x).powi(2)).sum::<f64>();
    let syy=ys.iter().map(|y|(y-my).powi(2)).sum::<f64>();
    let se=(sse/(n-2) as f64/sxx).sqrt(); let t=t95(n-2);
    Some(Fit{n,slope,se,lo:slope-t*se,hi:slope+t*se,intercept,r2:1.0-sse/syy})
}
fn select<'a>(c: &'a [Cell], ladder: &str, arm: &str) -> Vec<&'a Cell> {
    c.iter().filter(|x|x.status=="complete"&&x.ladder==ladder&&x.arm==arm).collect()
}
fn fit_cells(c: &[&Cell], per_rank: bool) -> Option<Fit> {
    let xs=c.iter().map(|x|(x.n as f64).log2()).collect::<Vec<_>>();
    let ys=c.iter().map(|x|if per_rank{(x.cost as f64/x.rank as f64).log2()}else{(x.cost as f64).log2()}).collect::<Vec<_>>();
    fit(&xs,&ys)
}
fn pf(out:&mut String,label:&str,f:Option<Fit>) {
    if let Some(f)=f { writeln!(out,"FIT {} n={} slope={:.6} CI95=[{:.6},{:.6}] se={:.6} intercept={:.6} R2={:.6}",
        label,f.n,f.slope,f.lo,f.hi,f.se,f.intercept,f.r2).unwrap(); }
}
fn main() {
    let path=std::env::args().nth(1).unwrap_or_else(||"results.txt".into());
    let data=std::fs::read_to_string(path).unwrap();
    let cells=data.lines().filter(|l|l.starts_with("[cell]")).map(parse).collect::<Vec<_>>();
    for c in &cells {
        assert_eq!(c.cost,c.residual_adds+c.target_adds+c.f_lookups+c.lp_lookups+c.full+c.collisions);
        if c.arm=="single-LP" { assert_eq!(c.f_lookups,c.full+c.partials); }
        if c.status=="complete" { assert_eq!(c.rank,c.b+1); }
        assert!(c.distinct<=c.full as usize+c.collisions as usize);
    }
    let mut out=String::new();
    writeln!(out,"CELLS total={} complete={} unfinished={}",cells.len(),cells.iter().filter(|c|c.status=="complete").count(),cells.iter().filter(|c|c.status!="complete").count()).unwrap();
    for ladder in ["prime","torsion"] {
        for arm in ["plain","single-LP"] {
            let s=select(&cells,ladder,arm);
            pf(&mut out,&format!("{} {} total",ladder,arm),fit_cells(&s,false));
            pf(&mut out,&format!("{} {} per_rank",ladder,arm),fit_cells(&s,true));
            if !s.is_empty() {
                let betas=s.iter().map(|c|c.beta).collect::<Vec<_>>();
                writeln!(out,"BETA {} {} min={:.6} max={:.6}",ladder,arm,betas.iter().copied().fold(f64::INFINITY,f64::min),betas.iter().copied().fold(f64::NEG_INFINITY,f64::max)).unwrap();
            }
        }
        // Insert through an intermediate pair of Option to keep matched seeds exact.
        let mut pp:HashMap<(u64,u64),(Option<&Cell>,Option<&Cell>)>=HashMap::new();
        for c in cells.iter().filter(|c|c.status=="complete"&&c.ladder==ladder) {
            let e=pp.entry((c.n,c.seed)).or_default(); if c.arm=="plain"{e.0=Some(c)}else{e.1=Some(c)}
        }
        let mut xs=vec![];let mut ys=vec![];
        for ((n,_),(p,s)) in pp {if let(Some(p),Some(s))=(p,s){xs.push((n as f64).log2());ys.push((p.cost as f64).log2()-(s.cost as f64).log2());}}
        pf(&mut out,&format!("{} paired plain-minus-single",ladder),fit(&xs,&ys));
    }
    let fp=fit_cells(&select(&cells,"prime","plain"),false);
    let fs=fit_cells(&select(&cells,"prime","single-LP"),false);
    let tp=fit_cells(&select(&cells,"torsion","plain"),false);
    let ts=fit_cells(&select(&cells,"torsion","single-LP"),false);
    for (label,a,b) in [("torsion-minus-prime plain",tp.as_ref(),fp.as_ref()),("torsion-minus-prime single",ts.as_ref(),fs.as_ref())] {
        if let(Some(a),Some(b))=(a,b){let d=a.slope-b.slope;let se=(a.se*a.se+b.se*b.se).sqrt();writeln!(out,"DIFF {} slope={:.6} approx95=[{:.6},{:.6}]",label,d,d-1.96*se,d+1.96*se).unwrap();}
    }
    // Aggregate collision normalisation by ladder and arm.
    for ladder in ["prime","torsion","toy-quotient","toy-prime"] {
        let s=cells.iter().filter(|c|c.status=="complete"&&c.ladder==ladder&&c.arm=="single-LP").collect::<Vec<_>>();
        let obs=s.iter().map(|c|c.collisions).sum::<u64>(); let exp=s.iter().map(|c|c.expected).sum::<f64>();
        let full=s.iter().map(|c|c.full).sum::<u64>(); let fl=s.iter().map(|c|c.f_lookups).sum::<u64>();
        let expected_full=s.iter().map(|c|2.0*c.b as f64/(c.n as f64)*c.f_lookups as f64).sum::<f64>();
        writeln!(out,"AGG {} single cells={} collisions={} expected={:.6} ratio={:.6} full={} expected_full={:.6} full_ratio={:.6} partials={} F_lookups={}",
            ladder,s.len(),obs,exp,obs as f64/exp,full,expected_full,full as f64/expected_full,s.iter().map(|c|c.partials).sum::<u64>(),fl).unwrap();
    }
    // Toy matched means and ratios, separately at each B and arm.
    for b in [8usize,16] { for arm in ["plain","single-LP"] {
        let q=cells.iter().filter(|c|c.status=="complete"&&c.ladder=="toy-quotient"&&c.b==b&&c.arm==arm).collect::<Vec<_>>();
        let p=cells.iter().filter(|c|c.status=="complete"&&c.ladder=="toy-prime"&&c.b==b&&c.arm==arm).collect::<Vec<_>>();
        let mean=|v:&Vec<&Cell>,f:fn(&Cell)->f64|v.iter().map(|c|f(c)).sum::<f64>()/v.len() as f64;
        let qc=mean(&q,|c|c.cost as f64);let pc=mean(&p,|c|c.cost as f64);
        let qr=mean(&q,|c|c.cost as f64/c.rank as f64);let pr=mean(&p,|c|c.cost as f64/c.rank as f64);
        writeln!(out,"TOY B={} arm={} quotient_mean_cost={:.6} prime_mean_cost={:.6} cost_ratio={:.6} quotient_cost_per_rank={:.6} prime_cost_per_rank={:.6} cpr_ratio={:.6} N_ratio={:.6} sqrt_N_ratio={:.6}",
            b,arm,qc,pc,qc/pc,qr,pr,qr/pr,q[0].n as f64/p[0].n as f64,(q[0].n as f64/p[0].n as f64).sqrt()).unwrap();
    }}
    // Compact table containing every attempted collection cell.
    writeln!(out,"\n| ladder | curve | N | B | seed | arm | status | targets | residual adds | target adds | F lookups | LP lookups | full | partials | collisions | distinct | rank | cost | cost/rank | collision ratio | seconds |").unwrap();
    writeln!(out,"|---|---|---:|---:|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|").unwrap();
    for c in &cells {
        let cr=if c.expected>0.0{c.collisions as f64/c.expected}else{f64::NAN};
        writeln!(out,"| {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {:.4} | {:.4} | {:.3} |",
            c.ladder,c.curve,c.n,c.b,c.seed,c.arm,c.status,c.targets,c.residual_adds,c.target_adds,c.f_lookups,c.lp_lookups,c.full,c.partials,c.collisions,c.distinct,c.rank,c.cost,c.cost as f64/c.rank.max(1) as f64,cr,c.seconds).unwrap();
    }
    print!("{}",out);
}
