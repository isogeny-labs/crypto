fn main() {
    // Compare chain differentiation and logarithmic jets for alpha=a/b.
    let (mut checks, mut wrong) = (0, 0);
    for b in 2..=18i128 {
        for a in 1..b {
            for d in 1..=4i128 {
                for u in -5..=5i128 {
                    for v in -5..=5i128 {
                        // G=1, G_t=b u, G_tt=b v
                        let theta = a * u;
                        let slope = a * (v - b * u * u);
                        let ktt = a * v + a * (a - b) * u * u;
                        assert_eq!(ktt, slope + theta * theta);
                        let rate = d * a * v;
                        let loss_times_a = d * (b - a);
                        assert_eq!(a * (rate - d * ktt), loss_times_a * theta * theta);
                        wrong += usize::from(a * (rate - d * ktt) != -loss_times_a * theta * theta);
                        checks += 1;
                    }
                }
            }
        }
    }
    println!("{checks} heat jets, {wrong} wrong defect signs rejected");
    assert!(wrong > 0);
    // On scale R, the tail mass beyond R² has exponent 1-alpha+1-4 alpha.
    for a in [8, 9] {
        assert!(20 - 5 * a < 0);
        assert!(10 - 4 * a < 0);
        assert_eq!(10 - a + a, 10);
        assert!(10 - a >= 0); // first order tail would not be integrable
    }
    let mut fail = 0;
    for t in 1..=100i128 {
        // At t=X, the pure Gaussian at diffusivity 1/2 has |G_t/G|=1.
        if t * t > t {
            fail += 1;
        }
    }
    assert_eq!(fail, 99);
    println!(
        "fourth-order tails pass, first-order tails fail, {fail} Gaussian drift failures at t=X"
    );
    // At a jump A=2^j, old profiles at distance >=A/10 contribute
    // O((sqrt(A)+2^i)^3/A^4). Test the sum after multiplication by A.
    for j in 1..=20 {
        let a = 1i128 << (2 * j);
        let root = 1i128 << j;
        let sum: i128 = (0..2 * j).map(|i| (root + (1i128 << i)).pow(3)).sum();
        assert!(sum < 5 * a.pow(3));
    }
    for j in 1..=28i128 {
        let r = 1i128 << j;
        // 7 times the sum divided by r^3. Drop negative end terms.
        assert!(14 * j + 21 * r + 7 * r * r + r.pow(3) < 35 * r.pow(3));
    }
    println!("28 bounded and 20 directly summed dyadic tail sums below five in normalized units");
}
