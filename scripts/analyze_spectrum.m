% MATLAB Audio Frequency Analysis Script
[data, fs] = audioread('sa.wav');

% If the audio is stereo, convert it to mono
if size(data, 2) > 1
    data = mean(data, 2);
end

num_samples = length(data);

% 1. Compute the Fast Fourier Transform (FFT)
fft_data = fft(data);
fft_mag = abs(fft_data(1:floor(num_samples/2)+1)); % Take positive frequencies
frequencies = (0:floor(num_samples/2)) * (fs / num_samples);

% 2. Plot the Frequency Spectrum
figure;
plot(frequencies, fft_mag, 'LineWidth', 1.5);
title('Frequency Spectrum of sa.wav');
xlabel('Frequency (Hz)');
ylabel('Magnitude / Energy');
grid on;
xlim([0 22050]); % Show up to the Nyquist limit for 44.1kHz

% 3. Find the 99% Energy Occupied Bandwidth
cumulative_energy = cumsum(fft_mag.^2);
total_energy = cumulative_energy(end);
target_energy = 0.99 * total_energy;

% Find the frequency index where cumulative energy crosses 99%
cutoff_idx = find(cumulative_energy >= target_energy, 1);
max_important_freq = frequencies(cutoff_idx);

fprintf('\n--- Audio Analysis Results ---\n');
fprintf('Original Sample Rate: %d Hz\n', fs);
fprintf('99%% of the audio energy is below: %.2f Hz\n', max_important_freq);
fprintf('Safe Downsampling Rate to use: %d Hz\n', round(max_important_freq * 2));