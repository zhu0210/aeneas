//@ [!lean] skip
pub fn bound32(x: f32, lo: f32, hi: f32) -> f32 {
    x.clamp(lo, hi)
}
pub fn bound64(x: f64, lo: f64, hi: f64) -> f64 {
    x.clamp(lo, hi)
}

#[test]
fn float_clamp() {
    assert_eq!(bound32(-0.0, 0.0, 1.0).to_bits(), (-0.0f32).to_bits());
    assert_eq!(bound64(0.0, -1.0, -0.0).to_bits(), 0);
    assert!(bound32(f32::NAN, 0.0, 1.0).is_nan());
    assert!(bound64(f64::NAN, 0.0, 1.0).is_nan());
    assert_eq!(bound32(f32::INFINITY, 0.0, 1.0), 1.0);
    assert_eq!(bound64(f64::NEG_INFINITY, 0.0, 1.0), 0.0);
}

#[test]
#[should_panic]
fn invalid_order() {
    bound32(1.0, 2.0, 1.0);
}

#[test]
#[should_panic]
fn unordered_bound() {
    bound64(0.0, f64::NAN, 1.0);
}
