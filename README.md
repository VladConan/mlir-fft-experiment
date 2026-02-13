# ⚡ High-Performance FFT with LLVM MLIR

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Language](https://img.shields.io/badge/language-MLIR%20%2F%20C%2B%2B-red)
![Platform](https://img.shields.io/badge/platform-macOS%20(Apple%20Silicon)-lightgrey)

An experimental project demonstrating how to generate high-performance numerical code using **LLVM MLIR** (Multi-Level Intermediate Representation). 

This repository implements the **Cooley-Tukey Fast Fourier Transform (FFT)** algorithm entirely in MLIR, compiles it via LLVM to machine code, and benchmarks it against **NumPy**.

## 🚀 The Experiment

We started with a question: **Can we beat or match optimized production libraries (like NumPy) by generating low-level IR code directly, bypassing C++?**

The pipeline:
1.  **Algorithm:** Cooley-Tukey FFT (Recursive/Iterative $O(N \log N)$).
2.  **Implementation:** Written in raw MLIR (using `scf`, `complex`, `memref`, and `arith` dialects).
3.  **Compilation:** Lowered to LLVM IR -> Object File -> Linked with a minimal C++ driver.
4.  **Hardware:** Apple M-Series (ARM64).

## 📊 Benchmark Results

We compared three implementations processing **4096 samples**:

1.  **Naive DFT:** Standard $O(N^2)$ implementation (Baseline).
2.  **MLIR FFT:** Our Cooley-Tukey implementation (Scalar, `-mcpu=native`).
3.  **NumPy:** Production-grade library (uses SIMD/AVX/NEON optimized backends like PocketFFT/MKL).

![Benchmark Chart](./benchmark_results.png)

| Implementation | Complexity | Time (ms) | Speedup vs Naive | Gap to NumPy |
| :--- | :--- | :--- | :--- | :--- |
| **Naive DFT** | $O(N^2)$ | 83.000 ms | 1x | - |
| **MLIR FFT** | $O(N \log N)$ | **0.058 ms** | **~1430x** | +2.07x |
| **NumPy** | $O(N \log N)$ | 0.028 ms | ~2960x | Baseline |

### Key Takeaways
* **Massive Speedup:** Changing the algorithm at the IR level resulted in a **1400x** performance boost over the naive approach.
* **Near-Production Performance:** The MLIR code is only **~2x slower** than NumPy.
* **The Difference:** NumPy uses handcrafted SIMD (Vector) instructions (processing 4 floats at once). Our MLIR implementation currently uses scalar instructions. Adding the MLIR `vector` dialect would likely bridge this final gap.

## 🛠 Project Structure

* `kernel.mlir`: The core FFT logic (Bit-reversal + Butterflies) written in MLIR.
* `main.cpp`: A C++ driver that handles WAV file I/O, prepares memory, and measures execution time.
* `build.sh`: A script that runs the full lowering pipeline (`mlir-opt` -> `mlir-translate` -> `llc` -> `clang++`).
* `check.py`: Python script to verify numerical correctness against NumPy.

## 🏁 Quick Start

### Prerequisites
* **LLVM 17+** (with MLIR tools: `mlir-opt`, `mlir-translate`, `llc`).
* **Clang++**.
* **Python 3** (for verification and plotting).

On macOS (Homebrew):
```bash
brew install llvm
export PATH="/opt/homebrew/opt/llvm/bin:$PATH"

Building and Running
Clone the repository:

git clone [https://github.com/your-username/mlir-fft-experiment.git](https://github.com/your-username/mlir-fft-experiment.git)

cd mlir-fft-experiment

uv sync

Build the project:

./build.sh


Run the benchmark:
Provide a WAV file (PCM 16-bit recommended) to test.

./mlir_fft_bench gen_1khz.wav

uv run bench_numpy.py gen_1khz.wav