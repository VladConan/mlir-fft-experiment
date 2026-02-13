module {
  llvm.func @get_pi() -> f32 attributes {llvm.emit_c_interface, sym_visibility = "private"} {
    %0 = llvm.mlir.constant(3.14159274 : f32) : f32
    llvm.return %0 : f32
  }
  llvm.func @_mlir_ciface_get_pi() -> f32 attributes {llvm.emit_c_interface, sym_visibility = "private"} {
    %0 = llvm.call @get_pi() : () -> f32
    llvm.return %0 : f32
  }
  llvm.func @reverse_bits(%arg0: i64, %arg1: i64) -> i64 attributes {llvm.emit_c_interface, sym_visibility = "private"} {
    %0 = llvm.mlir.constant(0 : index) : i64
    %1 = llvm.mlir.constant(1 : index) : i64
    %2 = llvm.mlir.constant(2 : index) : i64
    llvm.br ^bb1(%0, %0, %arg0 : i64, i64, i64)
  ^bb1(%3: i64, %4: i64, %5: i64):  // 2 preds: ^bb0, ^bb2
    %6 = llvm.icmp "slt" %3, %arg1 : i64
    llvm.cond_br %6, ^bb2, ^bb3
  ^bb2:  // pred: ^bb1
    %7 = llvm.mul %4, %2 : i64
    %8 = llvm.urem %5, %2 : i64
    %9 = llvm.add %7, %8 : i64
    %10 = llvm.udiv %5, %2 : i64
    %11 = llvm.add %3, %1 : i64
    llvm.br ^bb1(%11, %9, %10 : i64, i64, i64)
  ^bb3:  // pred: ^bb1
    llvm.return %4 : i64
  }
  llvm.func @_mlir_ciface_reverse_bits(%arg0: i64, %arg1: i64) -> i64 attributes {llvm.emit_c_interface, sym_visibility = "private"} {
    %0 = llvm.call @reverse_bits(%arg0, %arg1) : (i64, i64) -> i64
    llvm.return %0 : i64
  }
  llvm.func @dft_kernel(%arg0: !llvm.ptr, %arg1: !llvm.ptr, %arg2: i64, %arg3: i64, %arg4: i64, %arg5: !llvm.ptr, %arg6: !llvm.ptr, %arg7: i64, %arg8: i64, %arg9: i64, %arg10: i64) attributes {llvm.emit_c_interface} {
    %0 = llvm.mlir.poison : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)>
    %1 = llvm.insertvalue %arg5, %0[0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %2 = llvm.insertvalue %arg6, %1[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %3 = llvm.insertvalue %arg7, %2[2] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %4 = llvm.insertvalue %arg8, %3[3, 0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %5 = llvm.insertvalue %arg9, %4[4, 0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %6 = llvm.mlir.poison : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)>
    %7 = llvm.insertvalue %arg0, %6[0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %8 = llvm.insertvalue %arg1, %7[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %9 = llvm.insertvalue %arg2, %8[2] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %10 = llvm.insertvalue %arg3, %9[3, 0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %11 = llvm.insertvalue %arg4, %10[4, 0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %12 = llvm.mlir.constant(0 : index) : i64
    %13 = llvm.mlir.constant(1 : index) : i64
    %14 = llvm.mlir.constant(12 : index) : i64
    llvm.br ^bb1(%12 : i64)
  ^bb1(%15: i64):  // 2 preds: ^bb0, ^bb2
    %16 = llvm.icmp "slt" %15, %arg10 : i64
    llvm.cond_br %16, ^bb2, ^bb3
  ^bb2:  // pred: ^bb1
    %17 = llvm.call @reverse_bits(%15, %14) : (i64, i64) -> i64
    %18 = llvm.extractvalue %11[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %19 = llvm.getelementptr inbounds|nuw %18[%15] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
    %20 = llvm.load %19 : !llvm.ptr -> !llvm.struct<(f32, f32)>
    %21 = llvm.extractvalue %5[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %22 = llvm.getelementptr inbounds|nuw %21[%17] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
    llvm.store %20, %22 : !llvm.struct<(f32, f32)>, !llvm.ptr
    %23 = llvm.add %15, %13 : i64
    llvm.br ^bb1(%23 : i64)
  ^bb3:  // pred: ^bb1
    %24 = llvm.call @get_pi() : () -> f32
    %25 = llvm.mlir.constant(-1.000000e+00 : f32) : f32
    %26 = llvm.fmul %24, %25 : f32
    %27 = llvm.mlir.constant(13 : index) : i64
    llvm.br ^bb4(%13 : i64)
  ^bb4(%28: i64):  // 2 preds: ^bb3, ^bb11
    %29 = llvm.icmp "slt" %28, %27 : i64
    llvm.cond_br %29, ^bb5, ^bb12
  ^bb5:  // pred: ^bb4
    %30 = llvm.shl %13, %28 : i64
    %31 = llvm.lshr %30, %13 : i64
    %32 = llvm.trunc %31 : i64 to i32
    %33 = llvm.sitofp %32 : i32 to f32
    %34 = llvm.fdiv %26, %33 : f32
    %35 = llvm.intr.cos(%34) : (f32) -> f32
    %36 = llvm.intr.sin(%34) : (f32) -> f32
    %37 = llvm.mlir.poison : !llvm.struct<(f32, f32)>
    %38 = llvm.insertvalue %35, %37[0] : !llvm.struct<(f32, f32)> 
    %39 = llvm.insertvalue %36, %38[1] : !llvm.struct<(f32, f32)> 
    llvm.br ^bb6(%12 : i64)
  ^bb6(%40: i64):  // 2 preds: ^bb5, ^bb10
    %41 = llvm.icmp "slt" %40, %arg10 : i64
    llvm.cond_br %41, ^bb7, ^bb11
  ^bb7:  // pred: ^bb6
    %42 = llvm.mlir.constant(1.000000e+00 : f32) : f32
    %43 = llvm.mlir.constant(0.000000e+00 : f32) : f32
    %44 = llvm.mlir.poison : !llvm.struct<(f32, f32)>
    %45 = llvm.insertvalue %42, %44[0] : !llvm.struct<(f32, f32)> 
    %46 = llvm.insertvalue %43, %45[1] : !llvm.struct<(f32, f32)> 
    llvm.br ^bb8(%12, %46 : i64, !llvm.struct<(f32, f32)>)
  ^bb8(%47: i64, %48: !llvm.struct<(f32, f32)>):  // 2 preds: ^bb7, ^bb9
    %49 = llvm.icmp "slt" %47, %31 : i64
    llvm.cond_br %49, ^bb9, ^bb10
  ^bb9:  // pred: ^bb8
    %50 = llvm.add %40, %47 : i64
    %51 = llvm.add %50, %31 : i64
    %52 = llvm.extractvalue %5[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %53 = llvm.getelementptr inbounds|nuw %52[%50] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
    %54 = llvm.load %53 : !llvm.ptr -> !llvm.struct<(f32, f32)>
    %55 = llvm.extractvalue %5[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %56 = llvm.getelementptr inbounds|nuw %55[%51] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
    %57 = llvm.load %56 : !llvm.ptr -> !llvm.struct<(f32, f32)>
    %58 = llvm.extractvalue %48[0] : !llvm.struct<(f32, f32)> 
    %59 = llvm.extractvalue %48[1] : !llvm.struct<(f32, f32)> 
    %60 = llvm.extractvalue %57[0] : !llvm.struct<(f32, f32)> 
    %61 = llvm.extractvalue %57[1] : !llvm.struct<(f32, f32)> 
    %62 = llvm.mlir.poison : !llvm.struct<(f32, f32)>
    %63 = llvm.fmul %60, %58 : f32
    %64 = llvm.fmul %61, %59 : f32
    %65 = llvm.fsub %63, %64 : f32
    %66 = llvm.fmul %59, %60 : f32
    %67 = llvm.fmul %58, %61 : f32
    %68 = llvm.fadd %66, %67 : f32
    %69 = llvm.insertvalue %65, %62[0] : !llvm.struct<(f32, f32)> 
    %70 = llvm.insertvalue %68, %69[1] : !llvm.struct<(f32, f32)> 
    %71 = llvm.extractvalue %54[0] : !llvm.struct<(f32, f32)> 
    %72 = llvm.extractvalue %54[1] : !llvm.struct<(f32, f32)> 
    %73 = llvm.extractvalue %70[0] : !llvm.struct<(f32, f32)> 
    %74 = llvm.extractvalue %70[1] : !llvm.struct<(f32, f32)> 
    %75 = llvm.mlir.poison : !llvm.struct<(f32, f32)>
    %76 = llvm.fadd %71, %73 : f32
    %77 = llvm.fadd %72, %74 : f32
    %78 = llvm.insertvalue %76, %75[0] : !llvm.struct<(f32, f32)> 
    %79 = llvm.insertvalue %77, %78[1] : !llvm.struct<(f32, f32)> 
    %80 = llvm.extractvalue %54[0] : !llvm.struct<(f32, f32)> 
    %81 = llvm.extractvalue %54[1] : !llvm.struct<(f32, f32)> 
    %82 = llvm.extractvalue %70[0] : !llvm.struct<(f32, f32)> 
    %83 = llvm.extractvalue %70[1] : !llvm.struct<(f32, f32)> 
    %84 = llvm.mlir.poison : !llvm.struct<(f32, f32)>
    %85 = llvm.fsub %80, %82 : f32
    %86 = llvm.fsub %81, %83 : f32
    %87 = llvm.insertvalue %85, %84[0] : !llvm.struct<(f32, f32)> 
    %88 = llvm.insertvalue %86, %87[1] : !llvm.struct<(f32, f32)> 
    %89 = llvm.extractvalue %5[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %90 = llvm.getelementptr inbounds|nuw %89[%50] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
    llvm.store %79, %90 : !llvm.struct<(f32, f32)>, !llvm.ptr
    %91 = llvm.extractvalue %5[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %92 = llvm.getelementptr inbounds|nuw %91[%51] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
    llvm.store %88, %92 : !llvm.struct<(f32, f32)>, !llvm.ptr
    %93 = llvm.extractvalue %48[0] : !llvm.struct<(f32, f32)> 
    %94 = llvm.extractvalue %48[1] : !llvm.struct<(f32, f32)> 
    %95 = llvm.extractvalue %39[0] : !llvm.struct<(f32, f32)> 
    %96 = llvm.extractvalue %39[1] : !llvm.struct<(f32, f32)> 
    %97 = llvm.mlir.poison : !llvm.struct<(f32, f32)>
    %98 = llvm.fmul %95, %93 : f32
    %99 = llvm.fmul %96, %94 : f32
    %100 = llvm.fsub %98, %99 : f32
    %101 = llvm.fmul %94, %95 : f32
    %102 = llvm.fmul %93, %96 : f32
    %103 = llvm.fadd %101, %102 : f32
    %104 = llvm.insertvalue %100, %97[0] : !llvm.struct<(f32, f32)> 
    %105 = llvm.insertvalue %103, %104[1] : !llvm.struct<(f32, f32)> 
    %106 = llvm.add %47, %13 : i64
    llvm.br ^bb8(%106, %105 : i64, !llvm.struct<(f32, f32)>)
  ^bb10:  // pred: ^bb8
    %107 = llvm.add %40, %30 : i64
    llvm.br ^bb6(%107 : i64)
  ^bb11:  // pred: ^bb6
    %108 = llvm.add %28, %13 : i64
    llvm.br ^bb4(%108 : i64)
  ^bb12:  // pred: ^bb4
    llvm.return
  }
  llvm.func @_mlir_ciface_dft_kernel(%arg0: !llvm.ptr, %arg1: !llvm.ptr, %arg2: i64) attributes {llvm.emit_c_interface} {
    %0 = llvm.load %arg0 : !llvm.ptr -> !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)>
    %1 = llvm.extractvalue %0[0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %2 = llvm.extractvalue %0[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %3 = llvm.extractvalue %0[2] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %4 = llvm.extractvalue %0[3, 0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %5 = llvm.extractvalue %0[4, 0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %6 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)>
    %7 = llvm.extractvalue %6[0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %8 = llvm.extractvalue %6[1] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %9 = llvm.extractvalue %6[2] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %10 = llvm.extractvalue %6[3, 0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    %11 = llvm.extractvalue %6[4, 0] : !llvm.struct<(ptr, ptr, i64, array<1 x i64>, array<1 x i64>)> 
    llvm.call @dft_kernel(%1, %2, %3, %4, %5, %7, %8, %9, %10, %11, %arg2) : (!llvm.ptr, !llvm.ptr, i64, i64, i64, !llvm.ptr, !llvm.ptr, i64, i64, i64, i64) -> ()
    llvm.return
  }
}

