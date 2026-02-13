import numpy as np
import scipy.io.wavfile as wav
import timeit
import sys

def benchmark(wav_path):
    # 1. Подготовка данных (вне замера времени)
    try:
        rate, data = wav.read(wav_path)
    except FileNotFoundError:
        print("File not found!")
        return

    if len(data.shape) > 1:
        data = data[:, 0]
    
    # Нормализация и обрезка до 4096 (как в C++)
    data = data.astype(np.float32) / 32768.0
    N = 4096
    data = data[:N]

    print(f"Benchmarking Numpy FFT on {N} samples...")

    # 2. Функция, которую будем тестировать
    def run_fft():
        return np.fft.fft(data)

    # 3. Запуск 10,000 раз
    iterations = 10000
    
    # timeit возвращает суммарное время за все итерации
    total_time = timeit.timeit(run_fft, number=iterations)
    avg_time = total_time / iterations

    print(f"Total time for {iterations} runs: {total_time:.4f} s")
    print(f"Average time per run: {avg_time:.8f} s ({avg_time * 1000:.4f} ms)")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 bench_numpy.py <wav_file>")
    else:
        benchmark(sys.argv[1])