import numpy as np
import sys
import scipy.io.wavfile as wav

def check_fft(wav_path, mlir_output_path):
    print(f"--- Verifying {wav_path} ---")
    
    # 1. Читаем WAV и готовим эталон (Numpy)
    rate, data = wav.read(wav_path)
    
    # Если стерео, берем один канал, как в C++
    if len(data.shape) > 1:
        data = data[:, 0]
        
    # Нормализация как в C++ (делить на 32768)
    data = data.astype(np.float32) / 32768.0
    
    # Берем те же 4096 сэмплов (или сколько было в C++)
    N = 4096 
    data = data[:N]
    
    # Эталонный FFT
    ref_fft = np.fft.fft(data)
    
    # 2. Читаем результат MLIR
    try:
        with open(mlir_output_path, 'r') as f:
            lines = f.readlines()
    except FileNotFoundError:
        print("Error: output.txt not found. Run ./mlir_fft_bench first.")
        return

    mlir_data = []
    for line in lines:
        parts = line.strip().split()
        if len(parts) >= 2:
            # Парсим "Real Imag"
            val = complex(float(parts[0]), float(parts[1]))
            mlir_data.append(val)
            
    mlir_fft = np.array(mlir_data)

    # 3. Сравнение
    if len(mlir_fft) != len(ref_fft):
        print(f"Size mismatch! MLIR: {len(mlir_fft)}, Numpy: {len(ref_fft)}")
        return

    # Вычисляем максимальную ошибку
    error = np.abs(mlir_fft - ref_fft)
    max_error = np.max(error)
    avg_error = np.mean(error)
    
    print(f"Max Absolute Error: {max_error:.6f}")
    print(f"Avg Absolute Error: {avg_error:.6f}")

    # Вердикт
    if max_error < 1e-4: # Допуск для float32
        print("✅ SUCCESS: Results match!")
    else:
        print("❌ FAILURE: Results diverge.")
        # Показать первые 5 различий
        print("\nFirst 5 mismatches:")
        for i in range(5):
            print(f"Idx {i}: MLIR={mlir_fft[i]:.4f}, Ref={ref_fft[i]:.4f}, Diff={error[i]:.4f}")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 check.py input.wav")
    else:
        check_fft(sys.argv[1], "output.txt")