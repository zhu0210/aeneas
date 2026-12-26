//@ [!lean] skip
//@ [lean] known-failure
// Lean's float model canonicalizes NaNs.
pub fn nan() -> f64 {
    const { 0.0f64 / 0.0f64 }
}
