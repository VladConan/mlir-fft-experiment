#include <iostream>
#include <vector>
#include <complex>
#include <fstream>
#include <chrono>

// --- ABI MLIR ---
// MLIR при генерации C-оберток ожидает структуру MemRef descriptor.
// Для 1D массива (rank 1) она выглядит так:
template<typename T>
struct MemRefDescriptor {
    T *allocated;
    T *aligned;
    int64_t offset;
    int64_t size;      // size[0]
    int64_t stride;    // stride[0]
};

// Объявление функции из MLIR (имя будет _mlir_ciface_ + имя_функции)
extern "C" void _mlir_ciface_dft_kernel(
    MemRefDescriptor<std::complex<float>> *input,
    MemRefDescriptor<std::complex<float>> *output,
    int64_t N
);

// --- WAV Header Struct ---
struct WavHeader {
    char riff[4]; int32_t total_size; char wave[4];
    char fmt[4]; int32_t fmt_size; int16_t audio_format; int16_t channels;
    int32_t sample_rate; int32_t byte_rate; int16_t block_align; int16_t bits_per_sample;
    char data[4]; int32_t data_size;
};

int main(int argc, char* argv[]) {
    if (argc < 2) {
        std::cerr << "Usage: " << argv[0] << " <input.wav>" << std::endl;
        return 1;
    }

    std::ifstream file(argv[1], std::ios::binary);
    if (!file) return 1;

    WavHeader header;
    file.read((char*)&header, sizeof(WavHeader));

    int num_samples = header.data_size / (header.bits_per_sample / 8);
    // Берем 4096 сэмплов (степень двойки) для теста FFT
    int process_n = 4096; 
    if (num_samples < process_n) process_n = num_samples;

    std::cout << "Processing " << process_n << " samples..." << std::endl;

    std::vector<int16_t> raw_data(process_n);
    file.read((char*)raw_data.data(), process_n * sizeof(int16_t));
    
    std::vector<std::complex<float>> input_vec(process_n);
    std::vector<std::complex<float>> output_vec(process_n);

    // Конвертация в float
    for(int i=0; i<process_n; i++) {
        input_vec[i] = std::complex<float>((float)raw_data[i] / 32768.0f, 0.0f);
    }

    // --- Подготовка структур для MLIR ---
    MemRefDescriptor<std::complex<float>> in_desc = {
        input_vec.data(), input_vec.data(), 0, process_n, 1
    };
    MemRefDescriptor<std::complex<float>> out_desc = {
        output_vec.data(), output_vec.data(), 0, process_n, 1
    };

    // --- БЕНЧМАРК (ЦИКЛ 10,000 раз) ---
    int iterations = 10000;
    std::cout << "Running benchmark (" << iterations << " iterations)..." << std::endl;

    auto start = std::chrono::high_resolution_clock::now();

    for(int i = 0; i < iterations; i++) {
        // Мы вызываем функцию много раз подряд.
        // Данные в output_vec будут перезаписываться, но для теста скорости это то, что нужно.
        // Мы измеряем чистую вычислительную мощь (compute bound).
        _mlir_ciface_dft_kernel(&in_desc, &out_desc, process_n);
    }

    auto end = std::chrono::high_resolution_clock::now();
    
    std::chrono::duration<double> diff = end - start;
    double total_time = diff.count();
    double avg_time = total_time / iterations;

    std::cout << "Total Time: " << total_time << " s" << std::endl;
    // Вывод в секундах и миллисекундах для удобного сравнения с Python
    std::cout << "Average MLIR Kernel Time: " << avg_time << " s (" 
              << avg_time * 1000.0 << " ms)" << std::endl;

    // --- Сохранение результата (последней итерации) в TEXT ---
    std::ofstream txtfile("output.txt");
    txtfile << std::scientific; 
    txtfile.precision(6);
    
    for(const auto& c : output_vec) {
        txtfile << c.real() << " " << c.imag() << "\n";
    }
    std::cout << "Saved result of last iteration to output.txt" << std::endl;

    return 0;
}