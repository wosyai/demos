target triple = "wasm32-wasi"

declare i32 @__original_main()

define void @_start() {
entry:
  %result = call i32 @__original_main()
  ret void
}

declare double @llvm.sqrt.f64(double)

define double @menu_sqrt(double %value) {
  %root = call double @llvm.sqrt.f64(double %value)
  ret double %root
}
