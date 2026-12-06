clear; clc; close all;
% CHECK_PITCH_SHIFT checks that pitch_shift changes the pitch by the right
% amount and keeps the length, and compares it with the built-in shiftPitch.
% Owner: Rujman (Role B)
% Output: results/figures/pitch_shift.png

cfg = get_config();
Fs = cfg.Fs;
N = cfg.N;
t = (0:N-1)' / Fs;
x = 0.5 * sin(2*pi*220*t);

semitoneList = [-2 2];
for i = 1:length(semitoneList)
    s = semitoneList(i);
    tic;
    y = pitch_shift(x, Fs, s);
    timeOurs = toc;

    % Pitch from the biggest FFT peak
    Y = abs(fft(y));
    [~, peakIndex] = max(Y(1:N/2));
    peakFreq = (peakIndex - 1) * Fs / N;
    expected = 220 * 2^(s/12);

    fprintf('%+d semitones: length %d (input %d), peak %.1f Hz, expected %.1f Hz, %.2f s\n', ...
        s, length(y), N, peakFreq, expected, timeOurs);

    if exist('shiftPitch', 'file') == 2
        yb = shiftPitch(x, s);
        Yb = abs(fft(yb));
        [~, peakIndex] = max(Yb(1:N/2));
        fprintf('   built-in shiftPitch peak: %.1f Hz\n', (peakIndex - 1) * Fs / N);
    end
end

%% Plot: spectrum before and after +2 semitones
y = pitch_shift(x, Fs, 2);
f = (0:N/2-1) * Fs / N;
X = abs(fft(x));
Y = abs(fft(y));

figure;
subplot(2,1,1);
plot(t(1:800), x(1:800)); hold on; plot(t(1:800), y(1:800)); hold off;
grid on; xlabel('Time (s)'); ylabel('Amplitude');
title('First 50 ms: original (220 Hz) and shifted +2 semitones (247 Hz)');
legend('original', 'shifted');
subplot(2,1,2);
plot(f, X(1:N/2)); hold on; plot(f, Y(1:N/2)); hold off;
grid on; xlabel('Frequency (Hz)'); ylabel('|X(f)|'); xlim([0 500]);
title('Spectrum: the peak moves from 220 Hz to 247 Hz');
legend('original', 'shifted');
saveas(gcf, fullfile(cfg.figuresDir, 'pitch_shift.png'));
disp('Saved results/figures/pitch_shift.png');
