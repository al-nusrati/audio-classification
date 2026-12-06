function f0 = pitch_cepstrum(x, Fs)
% PITCH_CEPSTRUM estimates the pitch of every frame using the real cepstrum.
% Output f0 is a numFrames x 1 column vector in Hz, NaN for unvoiced frames.
% It has the same length as pitch_autocorr so the two can be compared.
% Owner: Rujman (Role B)
%
% Real cepstrum of one frame:
%   c = real(ifft(log(abs(fft(frame)))))
% A voiced frame has harmonics spaced f0 apart in the spectrum. The log
% spectrum then ripples with period f0, and the inverse FFT turns that
% ripple into a peak at quefrency q = Fs / f0 samples.
%
% fft computes the same sum as DTFS.m from Lab 11, without the 1/N factor:
% fft(x) = N * DTFS(x). check_dtfs_fft.m checks this on one frame.

cfg = get_config();
frames = frame_signal(x, cfg.winLen, cfg.hopLen);
numFrames = size(frames, 2);

f0 = NaN(numFrames, 1);

w = hamming(cfg.winLen);
minQ = round(Fs / 500);              % 500 Hz  -> 32 samples
maxQ = round(Fs / 50);               % 50 Hz   -> 320 samples
voicedThreshold = 0.15;              % minimum cepstral peak height (0.1 marked 17% of white-noise frames as voiced)
silenceThreshold = 1e-4;

for k = 1:numFrames
    frame = frames(:, k);
    frame = frame - mean(frame);

    if sum(frame .^ 2) < silenceThreshold
        continue;
    end

    frame = frame .* w;                               % 1. window
    spectrum = abs(fft(frame));                       % 2. magnitude spectrum
    logSpectrum = log(spectrum + eps);                % 3. log
    c = real(ifft(logSpectrum));                      % 4. real cepstrum

    % 5. strongest peak inside the allowed quefrency range
    [peakValue, peakIndex] = max(c(minQ+1:maxQ+1));
    q = minQ + peakIndex - 1;

    if peakValue > voicedThreshold
        f0(k) = Fs / q;
    end
end

end
