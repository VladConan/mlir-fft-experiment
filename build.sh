#!/bin/bash

# Путь к LLVM
LLVM_PATH="/opt/homebrew/opt/llvm/bin"

echo "1. Optimizing MLIR and Lowering to LLVM Dialect..."

# ДОБАВЛЕН ФЛАГ: --llvm-request-c-wrappers
# Он обязателен, чтобы сгенерировать интерфейс, совместимый с C++ (MemRef descriptors)
$LLVM_PATH/mlir-opt kernel.mlir \
    --llvm-request-c-wrappers \
    --convert-scf-to-cf \
    --convert-complex-to-llvm \
    --convert-math-to-llvm \
    --convert-arith-to-llvm \
    --finalize-memref-to-llvm \
    --convert-cf-to-llvm \
    --convert-func-to-llvm \
    --reconcile-unrealized-casts \
    -o kernel_opt.mlir

if [ $? -ne 0 ]; then
    echo "❌ Error during MLIR optimization"
    exit 1
fi

echo "2. Translating to LLVM IR..."
$LLVM_PATH/mlir-translate --mlir-to-llvmir kernel_opt.mlir -o kernel.ll

if [ $? -ne 0 ]; then
    echo "❌ Error during Translation to LLVM IR"
    exit 1
fi

echo "3. Compiling LLVM IR to Object file (Aggressive Optimization)..."
# НОВЫЕ ФЛАГИ:
# -mcpu=native: Использовать все инструкции текущего процессора (NEON на Mac)
# -fp-contract=fast: Разрешить объединять умножение и сложение в одну инструкцию (FMA)
$LLVM_PATH/llc -O3 -filetype=obj -relocation-model=pic \
    -mcpu=native \
    -fp-contract=fast \
    kernel.ll -o kernel.o

echo "4. Linking with SYSTEM C++ driver..."
# Clang тоже просим использовать нативный CPU и быструю математику
clang++ -O3 -mcpu=native -ffast-math main.cpp kernel.o -o mlir_fft_bench

if [ $? -ne 0 ]; then
    echo "❌ Error during Linking"
    # Для отладки: если упадет, проверим символы снова
    nm kernel.o | grep dft
    exit 1
fi

echo "✅ Done! Run using: ./mlir_fft_bench <your_wav_file.wav>"