//@ [!lean] skip
//! Precision changes, including conversion through the From trait.
pub fn widen(x: f32) -> f64 {
    x as f64
}

pub fn via_from(x: f32) -> f64 {
    f64::from(x)
}

pub fn narrow(x: f64) -> f32 {
    x as f32
}

pub fn round_trip(x: f32) -> f32 {
    (x as f64) as f32
}

pub fn add_wide(x: f32, delta: f64) -> f32 {
    (f64::from(x) + delta) as f32
}

fn convert<T: From<f32>>(x: f32) -> T {
    T::from(x)
}

pub fn generic_widen(x: f32) -> f64 {
    convert(x)
}

#[test]
fn conversions() {
    for bits in [0, 0x80000000, 1, 0x007fffff, 0x00800000, 0x7f7fffff, 0xff800000] {
        let x = f32::from_bits(bits);
        assert_eq!(round_trip(x).to_bits(), bits);
        assert_eq!(widen(x).to_bits(), via_from(x).to_bits());
        assert_eq!(widen(x).to_bits(), generic_widen(x).to_bits());
    }
    assert!(round_trip(f32::NAN).is_nan());
    assert!(narrow(f64::NAN).is_nan());
    assert_eq!(widen(f32::from_bits(1)).to_bits(), 0x36a0000000000000);
    for (input, expected) in [
        (0x3ff0000010000000, 0x3f800000),
        (0x3ff0000030000000, 0x3f800002),
        (0xb690000000000000, 0x80000000),
        (0x3690000000000001, 1),
        (0x380fffffe0000000, 0x00800000),
        (0x47efffffefffffff, 0x7f7fffff),
        (0x47effffff0000000, 0x7f800000),
    ] {
        assert_eq!(narrow(f64::from_bits(input)).to_bits(), expected);
    }
    let delta = 2.0_f64.powi(-24) + 2.0_f64.powi(-52);
    assert_eq!(add_wide(1.0, delta).to_bits(), 0x3f800001);
    assert_eq!((1.0 + delta as f32).to_bits(), 0x3f800000);
}
