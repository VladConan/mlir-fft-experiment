module {
  // Константа PI
  func.func private @get_pi() -> f32 {
    %pi = arith.constant 3.14159265359 : f32
    return %pi : f32
  }

  // --- ФУНКЦИЯ ПЕРЕВОРОТА БИТОВ ---
  func.func private @reverse_bits(%val: index, %width: index) -> index {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %c2 = arith.constant 2 : index
    
    // ИСПРАВЛЕНИЕ ЗДЕСЬ:
    // Цикл возвращает 2 значения (index, index). Мы обязаны принять оба.
    // %res_final - перевернутый результат
    // %unused - остаток от val (нам он не нужен после цикла, но принять обязаны)
    
    %res_final, %unused = scf.for %i = %c0 to %width step %c1 iter_args(%res = %c0, %curr_val = %val) -> (index, index) {
       
       // Сдвигаем результат влево: res = res * 2
       %res_sh = arith.muli %res, %c2 : index
       
       // Берем последний бит: bit = curr_val % 2
       %bit = arith.remui %curr_val, %c2 : index
       
       // Добавляем бит: res = res + bit
       %res_new = arith.addi %res_sh, %bit : index
       
       // Сдвигаем исходное число вправо: val = val / 2
       %val_new = arith.divui %curr_val, %c2 : index
       
       scf.yield %res_new, %val_new : index, index
    }
    
    return %res_final : index
  }

  // --- ГЛАВНОЕ ЯДРО (Cooley-Tukey FFT) ---
  func.func @dft_kernel(%input: memref<?xcomplex<f32>>, %output: memref<?xcomplex<f32>>, %N: index) attributes { llvm.emit_c_interface } {
    
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    
    // Log2(N) = 12 (для 4096)
    %log_n = arith.constant 12 : index

    // 1. Bit-Reversal Permutation
    scf.for %i = %c0 to %N step %c1 {
       %rev_i = func.call @reverse_bits(%i, %log_n) : (index, index) -> index
       %val = memref.load %input[%i] : memref<?xcomplex<f32>>
       memref.store %val, %output[%rev_i] : memref<?xcomplex<f32>>
    }

    // Константы
    %pi = func.call @get_pi() : () -> f32
    %minus_one = arith.constant -1.0 : f32
    %pi_neg = arith.mulf %pi, %minus_one : f32

    // 2. Butterflies
    %log_n_plus_1 = arith.addi %log_n, %c1 : index
    
    scf.for %s = %c1 to %log_n_plus_1 step %c1 {
       
       %len = arith.shli %c1, %s : index
       %half_len = arith.shrui %len, %c1 : index
       
       %half_len_i32 = arith.index_cast %half_len : index to i32
       %half_len_f32 = arith.sitofp %half_len_i32 : i32 to f32
       %angle = arith.divf %pi_neg, %half_len_f32 : f32

       %cos_a = math.cos %angle : f32
       %sin_a = math.sin %angle : f32
       %wm = complex.create %cos_a, %sin_a : complex<f32>
       
       scf.for %k = %c0 to %N step %len {
          
          %one = arith.constant 1.0 : f32
          %zero = arith.constant 0.0 : f32
          %w_init = complex.create %one, %zero : complex<f32>

          // ИСПРАВЛЕНИЕ ЗДЕСЬ:
          // Этот цикл тоже возвращает значение (текущий w), мы должны его присвоить,
          // даже если он не нужен вне цикла.
          %unused_w = scf.for %j = %c0 to %half_len step %c1 iter_args(%w = %w_init) -> (complex<f32>) {
             
             %u_idx = arith.addi %k, %j : index
             %v_idx = arith.addi %u_idx, %half_len : index
             
             %u = memref.load %output[%u_idx] : memref<?xcomplex<f32>>
             %v_raw = memref.load %output[%v_idx] : memref<?xcomplex<f32>>
             
             %t = complex.mul %w, %v_raw : complex<f32>
             
             %u_new = complex.add %u, %t : complex<f32>
             %v_new = complex.sub %u, %t : complex<f32>
             
             memref.store %u_new, %output[%u_idx] : memref<?xcomplex<f32>>
             memref.store %v_new, %output[%v_idx] : memref<?xcomplex<f32>>
             
             %w_next = complex.mul %w, %wm : complex<f32>
             scf.yield %w_next : complex<f32>
          }
       }
    }
    return
  }
}