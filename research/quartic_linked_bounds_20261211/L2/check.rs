//! Finite incidence and adaptive-history checks. Only toy cyclic sets are used.
//! rustc --edition=2021 -O check.rs -o check
use std::collections::BTreeSet;

fn incidence(set: usize, r: usize, shift: usize) -> u64 {
    (0..r).filter(|&x| {
        let y = (x + shift) % r;
        set & (1 << x) != 0 && set & (1 << y) != 0
    }).count() as u64
}

fn offsets(r: usize, w: usize, menu: &[usize]) -> BTreeSet<usize> {
    let mut result = BTreeSet::new();
    for &u in menu {
        for d in 1..w {
            let a = d * u % r;
            result.insert(a.min(r - a));
        }
    }
    result
}

// Use direct enumeration of hits along every walk to test the offset cover.
// For every u there are w-d pairs with lag d. This is bounded by w per lag.
fn subsets(r: usize, menu: &[usize]) -> usize {
    let mut cases = 0;
    for w in 2..=r / 2 {
        let cover = offsets(r, w, menu);
        for set in 0usize..1 << r {
            let mut total = 0;
            for g in 1..r {
                let envelope: u64 = cover.iter().map(|a| incidence(set,r,a*g)).sum();
                total += envelope;
                for &u in menu {
                    let mut pairs = 0u64;
                    for start in 0..r {
                        let hits = (0..w).filter(|i| {
                            let x = (start + i*u*g) % r;
                            set & (1 << x) != 0
                        }).count() as u64;
                        pairs += hits * hits.saturating_sub(1) / 2;
                    }
                    assert!(pairs <= w as u64 * envelope);
                }
            }
            let k = set.count_ones() as u64;
            assert_eq!(total, cover.len() as u64 * k * k.saturating_sub(1));
            cases += 1;
        }
    }
    cases
}

// Four off-base labels. Each listed position admits one abstract triple,
// whose remaining entries are base labels. No label is exposed by a miss.
// Free connectivity among all exposed labels gives an adversary every link.
struct Toy {
    r: usize,
    support: Vec<usize>,
    menu: Vec<usize>,
    w: usize,
}

impl Toy {
    fn reward_scale(&self, remaining: usize) -> u64 {
        (self.r as u64 - 1).pow(remaining as u32)
    }

    fn direct(&self, exposed: usize) -> u64 {
        self.support.iter().filter(|&&mask| mask != 0 && mask & !exposed == 0).count() as u64
    }

    // An exact finite-state adversary. Entries have denominator (r-1)^budget.
    // One charged query exposes a freely chosen label. Alternatively choose a
    // walk length and stride, then choose the worst allowed conditional start law.
    fn value(&self, g: usize, carry: bool, line: bool) -> u64 {
        let mut dp = vec![[0u64;16]; self.w+1];
        for budget in 1..=self.w {
            for known in 0..16 {
                let mut best = 0;
                if line {
                    for label in 0..4 {
                        let next = known | (1 << label);
                        best = best.max(dp[budget-1][next] * self.reward_scale(1));
                    }
                }
                for length in 1..=budget {
                    for &u in &self.menu {
                        let mut sum = 0;
                        let mut least = u64::MAX;
                        for x in 0..self.r {
                            let mut history = known;
                            let mut linked = false;
                            for i in 0..length {
                                let entries = self.support[(x+i*g*u) % self.r];
                                if entries == 0 { continue; }
                                if entries & !history == 0 {
                                    linked = true;
                                    break;
                                }
                                history |= entries;
                            }
                            let left = budget - length;
                            let reward = if linked {
                                self.reward_scale(left)
                            } else {
                                dp[left][if carry { history } else { known }]
                            };
                            sum += reward;
                            least = least.min(reward);
                        }
                        // The extremal distribution omits a least valuable start.
                        let score = (sum-least) * self.reward_scale(length-1);
                        best = best.max(score);
                    }
                }
                dp[budget][known] = best;
            }
        }
        dp[self.w][0]
    }

    fn check(&self) {
        let sets: Vec<usize> = (0..4).map(|j| {
            self.support.iter().enumerate().filter(|(_,mask)| **mask & (1 << j) != 0)
                .map(|(i,_)| 1 << i).sum()
        }).collect();
        let cover = offsets(self.r,self.w,&self.menu);
        // Each earlier charged action exposes at most two labels in this toy.
        let max_direct = (0usize..16).filter(|k| k.count_ones() as usize <= 2*(self.w-1))
            .map(|k| self.direct(k)).max().unwrap();
        let scale = self.reward_scale(self.w);
        let mut sum = 0;
        let mut retained = 0;
        let mut queried = 0;
        let mut informative = 0;
        for g in 1..self.r {
            let optimum = self.value(g,true,true);
            let no_lines = self.value(g,true,false);
            let reset = self.value(g,false,false);
            assert!(optimum >= no_lines && no_lines >= reset);
            retained += usize::from(no_lines > reset);
            queried += usize::from(optimum > no_lines);
            let correlations: u64 = sets.iter().map(|&set| {
                cover.iter().map(|a| incidence(set,self.r,a*g)).sum::<u64>()
            }).sum();
            let rhs = self.w as u64 * (max_direct + correlations);
            assert!(optimum <= scale);
            assert!(optimum * (self.r as u64 - 1) <= rhs * scale);
            informative += usize::from(rhs < self.r as u64 - 1);
            sum += optimum;
        }
        let pair_sum: u64 = sets.iter().map(|set| {
            let n = set.count_ones() as u64;
            n * n.saturating_sub(1)
        }).sum();
        let directions = self.r as u64 - 1;
        let bound = self.w as u64 * (directions*max_direct + cover.len() as u64 * pair_sum);
        assert!(sum*directions <= scale*bound);
        assert!(informative > 0 && retained > 0 && queried > 0);
        println!("r={} W={} m={} direct_cap={} offsets={} mean={}/{} upper={}/{} informative={} retention_gains={} query_gains={}",
            self.r,self.w,self.menu.len(),max_direct,cover.len(),sum,scale*directions,
            bound,directions*directions,informative,retained,queried);
    }
}

fn controls() {
    // A fresh stride chosen after observing X can force the second position
    // to zero for every nonzero X. A fixed preselected stride cannot do so.
    let r = 11;
    let after = (1..r).filter(|x| (1..r).any(|u| (x+u)%r == 0)).count();
    assert_eq!(after,r-1);
    assert!(after > 2);
    // If the purported singleton menu can depend on g, u(g)g=1 always.
    let total: u64 = (1..r).map(|g| {
        let inverse = (1..r).find(|u| u*g%r == 1).unwrap();
        incidence(3,r,g*inverse)
    }).sum();
    assert_eq!(total,10);
    assert!(total > 2);
    // Two one-step walks can link via a retained label, with no within-walk pair.
    let mut history = 0;
    let links = [1usize,1].map(|mask| {
        let linked = mask & !history == 0;
        history |= mask;
        linked
    });
    assert_eq!(links,[false,true]);
    assert_eq!(offsets(11,3,&[1,2,10]).len(),3);
    assert_eq!(offsets(101,4,&[1,4,16]).len(),9);
    println!("controls: late choice {after}/10 vs 2/10; input-dependent menu {total} vs 2; carry, overlaps and disjointness checked");
}

fn main() {
    controls();
    for r in [5,7,11,13] {
        let cases = subsets(r,&[1,2,3,r-1]);
        println!("r={r} subset-horizon cases={cases}");
    }
    for r in [29,43] {
        for w in [2,3,4] {
            for menu in [vec![1],vec![1,2],vec![1,3,r-1]] {
                let mut support = vec![0;r];
                for (position,mask) in [(0,1),(2,3),(7,4),(11,12),(16,8)] {
                    support[position] = mask;
                }
                Toy { r, support, menu, w }.check();
            }
        }
    }
}
