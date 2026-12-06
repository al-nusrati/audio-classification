function M = mfcc_extract(x, Fs)
% MFCC_EXTRACT calculates the mel-frequency cepstral coefficients of a clip.
% Output M is a 13 x numFrames matrix (13 x 398 for a 4 s clip).
% Owner: Rujman (Role B)
%
% Steps for every frame:
%   1. Hamming window
%   2. power spectrum |FFT|^2 (NFFT = 512, keep bins 0 to NFFT/2)
%   3. mel filterbank (26 triangles, mel_filterbank.m)
%   4. log of each filter energy
%   5. DCT-II, written as a for loop
%   6. keep the first 13 coefficients
% check_mfcc.m compares the result with the built-in mfcc (Audio Toolbox).

cfg = get_config();
frames = frame_signal(x, cfg.winLen, cfg.hopLen);
numFrames = size(frames, 2);

NFFT = 512;
numFilters = 26;
w = hamming(cfg.winLen);
melBank = mel_filterbank(Fs, NFFT, numFilters);      % 26 x 257

M = zeros(cfg.numMFCC, numFrames);

for k = 1:numFrames
    frame = frames(:, k) .* w;                       % 1. window

    spectrum = abs(fft(frame, NFFT)) .^ 2;           % 2. power spectrum
    spectrum = spectrum(1:NFFT/2 + 1);

    melEnergy = melBank * spectrum;                  % 3. mel filterbank (26 x 1)

    logEnergy = log(melEnergy + eps);                % 4. log

    % 5. DCT-II: c(n) = sum over m of logEnergy(m) * cos(pi*(n-1)*(m-0.5)/numFilters)
    c = zeros(cfg.numMFCC, 1);
    for n = 1:cfg.numMFCC
        total = 0;
        for m = 1:numFilters
            total = total + logEnergy(m) * cos(pi * (n - 1) * (m - 0.5) / numFilters);
        end
        c(n) = total;
    end

    % Orthonormal scaling, the same as the built-in dct
    c(1) = c(1) * sqrt(1 / numFilters);
    c(2:end) = c(2:end) * sqrt(2 / numFilters);

    M(:, k) = c;                                     % 6. keep 13
end

end
