import os
import scipy.io.wavfile as wavfile
import scipy.signal as signal
import numpy as np
def precision_mem_generator(wav_in, mem_out, target_rate=8000):
    if not os.path.exists(wav_in):
        print(f"Error: Could not find '{wav_in}' in this directory.")
        return
    sample_rate, data = wavfile.read(wav_in)
    data = data.astype(np.float64)
    if len(data.shape) > 1:
        data = data[:, 0]
    if np.max(np.abs(data)) == 0:
        print(f"Error: {wav_in} is entirely silent.")
        return
    if sample_rate != target_rate:
        num_samples = int(len(data) * target_rate / sample_rate)
        data = signal.resample(data, num_samples)
    data = data - np.mean(data)
    max_peak = np.max(np.abs(data))
    if max_peak > 0:
        data = (data / max_peak) * 32767.0
    int16_samples = np.clip(data, -32768, 32767).astype(np.int16)
    with open(mem_out, 'w') as f:
        for sample in int16_samples:
            unsigned_hex = int(sample) & 0xFFFF
            f.write(f"{unsigned_hex:04X}\n")
    print(f"Flawlessly generated '{mem_out}': Total Length is {len(int16_samples)} lines.")
if __name__ == "__main__":
    print("Generating precision memory arrays for Sa and Re...\n")
    precision_mem_generator("sa.wav", "sa.mem")
    precision_mem_generator("re.wav", "re.mem")