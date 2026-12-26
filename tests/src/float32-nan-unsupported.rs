//@ [!lean] skip
//@ [lean] known-failure
// Lean's float model canonicalizes NaNs.
pub fn nan() -> f32 {
    const { 0.0f32 / 0.0f32 }
}
