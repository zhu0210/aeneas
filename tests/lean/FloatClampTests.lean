module
meta import FloatClamp
import FloatClamp

set_option autoImplicit false
open Aeneas.Std float_clamp

example : Float32 → Float32 → Float32 → Result Float32 := @bound32
example : Float → Float → Float → Result Float := @bound64

-- Use the bits for signed zero and the predicate for NaN.
#guard (do let x ← bound32 (-0.0) 0.0 1.0; pure x.toBits : Result UInt32).reducesTo 0x80000000
#guard (do let x ← bound64 0.0 (-1.0) (-0.0); pure x.toBits : Result UInt64).reducesTo 0
#guard (do let x ← bound32 (0.0 / 0.0) 0.0 1.0; pure x.isNaN : Result Bool).reducesTo true
#guard (do let x ← bound64 (0.0 / 0.0) 0.0 1.0; pure x.isNaN : Result Bool).reducesTo true
#guard (bound32 (1.0 / 0.0) 0.0 1.0).reducesTo 1.0
#guard (bound64 (-1.0 / 0.0) 0.0 1.0).reducesTo 0.0
example : bound32 1.0 2.0 1.0 = .fail .assertionFailure := by
  simp only [Bind.bind, Pure.pure, bind_fail, ite_false,
    bound32, core.f32.clamp, massert,
    show ¬ ((2.0 : Float32) ≤ 1.0) by decide +kernel]
example : bound64 0.0 (0.0 / 0.0) 1.0 = .fail .assertionFailure := by
  simp only [Bind.bind, Pure.pure, bind_fail, ite_false,
    bound64, core.f64.clamp, massert,
    show ¬ ((0.0 / 0.0 : Float) ≤ 1.0) by decide +kernel]
