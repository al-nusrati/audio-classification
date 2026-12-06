clear; clc; close all;
% CHECK_DTFS_FFT shows on one frame that fft(x) = N * DTFS(x).
% The DTFS is written as a double for loop, as in DTFS.m from Lab 11:
%   a(k) = (1/N) * sum over n of x(n) * exp(-1j*2*pi*k*n/N)
% This is why pitch_cepstrum and mfcc_extract can use fft for speed.
% Owner: Rujman (Role B)

cfg = get_config();
Fs = cfg.Fs;
N = cfg.winLen;                       % one frame = 400 samples
n = (0:N-1)';
x = 0.5 * sin(2*pi*220*n/Fs) + 0.2 * sin(2*pi*660*n/Fs);

%% DTFS with loops (Lab 11 style)
a = zeros(N, 1);
for k = 0:N-1
    total = 0;
    for m = 0:N-1
        total = total + x(m+1) * exp(-1j*2*pi*k*m/N);
    end
    a(k+1) = total / N;
end

%% FFT
X = fft(x);

maxDiff = max(abs(X - N * a));
fprintf('max |fft(x) - N*DTFS(x)| = %.3e  (rounding error only)\n', maxDiff);

figure;
k = 0:N-1;
subplot(2,1,1);
stem(k, abs(N * a), '.');
grid on; xlabel('k'); ylabel('|N a_k|'); title('N times DTFS coefficients (loop)');
subplot(2,1,2);
stem(k, abs(X), '.');
grid on; xlabel('k'); ylabel('|X(k)|'); title('fft(x)');
saveas(gcf, fullfile(cfg.figuresDir, 'dtfs_vs_fft.png'));
disp('Saved results/figures/dtfs_vs_fft.png');
