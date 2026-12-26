module
import FloatCast

set_option autoImplicit false
open Aeneas.Std float_cast

example : Float32 → Result Float := @widen
example : Float → Result Float32 := @narrow
example (x : Float32) : via_from x = widen x := by rfl
example (x : Float32) : generic_widen x = widen x := by rfl
example (x : Float32) : round_trip x = .ok (core.f64.to_f32 (core.f32.to_f64 x)) := by
  simp only [round_trip, lift, bind_ok]
example (x : Float32) (delta : Float) :
    add_wide x delta = .ok (core.f64.to_f32 (Float.add (core.f32.to_f64 x) delta)) := by
  simp only [add_wide, lift, bind_ok]

-- Check the actual encoded words in the kernel, including the two tie parities,
-- signed underflow, the subnormal/normal boundary and the overflow threshold.
private def checkNarrow (input : UInt64) (expected : UInt32) : Bool :=
  (core.f64.to_f32 (Float.ofBits input)).toBits == expected

example : checkNarrow 0x3ff0000010000000 0x3f800000 := by decide +kernel
example : checkNarrow 0x3ff0000030000000 0x3f800002 := by decide +kernel
example : checkNarrow 0xb690000000000000 0x80000000 := by decide +kernel
example : checkNarrow 0x3690000000000001 1 := by decide +kernel
example : checkNarrow 0x380fffffe0000000 0x00800000 := by decide +kernel
example : checkNarrow 0x47efffffefffffff 0x7f7fffff := by decide +kernel
example : checkNarrow 0x47effffff0000000 0x7f800000 := by decide +kernel
example : checkNarrow 0xfff0000000000000 0xff800000 := by decide +kernel
example : (core.f32.to_f64 (Float32.ofBits 1)).toBits = 0x36a0000000000000 := by decide +kernel
example : (core.f32.to_f64 (Float32.ofBits 0x80000000)).toBits = 0x8000000000000000 := by
  decide +kernel
example : (core.f64.to_f32 (Float.ofBits 0x7ff8000000000012)).isNaN := by decide +kernel
example : (core.f32.to_f64 (Float32.ofBits 0x7fc00012)).isNaN := by decide +kernel
