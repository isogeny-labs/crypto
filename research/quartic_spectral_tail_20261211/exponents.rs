//! Power comparisons use a common denominator divisible by 27 and 1200.
pub fn verify() {
    const D: i128 = 21600;
    for d in [3,4,9,18,24,27,48,100,1200] { assert_eq!(D%d,0); }
    assert_eq!(8*D%576,0);
    let cap = D*5/18;
    let alpha = D/3;
    let edge = D*4/9;
    let w = D/3-3*alpha/16;
    assert_eq!(w*48,13*D);
    assert_eq!(w-27*D/100,D/1200);
    assert_eq!(2*cap*8+3*(7*D/24)-16*D/3,-8*D/576);
    assert_eq!(2*cap*8+3*(8*D/27),16*D/3);
    assert_eq!(2*(D/4)*8+3*edge,16*D/3);
    // Direct moment exponent g_k, multiplied by 2k. Since comparisons
    // are affine on the rectangle, check each corner against g_4.
    for k in 1i128..=4096 {
        for a in [0,edge] {
            for v in [D/4,cap] {
                let raw = (k-1)*a+v*k+D.max(k*v);
                assert!(8*raw>=2*k*(8*v+3*a));
            }
        }
        for a in [0,D] {
            let v = D/4;
            let raw = (k-1)*a+v*k+D.max(k*v);
            assert!(8*raw>=2*k*(8*v+3*a));
        }
    }
    println!("k=4 cap_power=8/27 w_at_third=13/48 slack=1/1200 cap_residual=-1/576 edge=4/9");
}
