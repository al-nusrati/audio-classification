function f0 = pitch_cepstrum(x, Fs)
% PITCH_CEPSTRUM estimates the pitch of every frame using the real cepstrum.
% Output f0 is a numFrames x 1 column vector in Hz, NaN for unvoiced frames.
% It has the same length as pitch_autocorr so the two can be compared.
% Owner: Rujman (Role B)
%
% STUB: returns NaN for every frame.
%
% TODO (Rujman): replace the stub with the loop below.
%   cfg = get_config();
%   frames = frame_signal(x, cfg.winLen, cfg.hopLen);
%   numFrames = size(frames, 2);
%   f0 = NaN(numFrames, 1);
%   w = hamming(cfg.winLen);
%   minQ = round(Fs / 500);
%   maxQ = round(Fs / 50);
%   for k = 1:numFrames
%       frame = frames(:, k) .* w;
%       c = real(ifft(log(abs(fft(frame)) + eps)));
%       [peakValue, peakIndex] = max(c(minQ+1:maxQ+1));
%       q = minQ + peakIndex - 1;
%       if peakValue > 0.1                       % voiced decision
%           f0(k) = Fs / q;
%       end
%   end
%
% fft is used here for speed. It computes the same sum as DTFS.m from
% Lab 11, without the 1/N factor: fft(x) = N * DTFS(x). Checking this on
% one frame is a good point for the report.
% For the comparison table, test both pitch methods on sine waves with a
% known frequency, clean and with noise.

cfg = get_config();
frames = frame_signal(x, cfg.winLen, cfg.hopLen);
numFrames = size(frames, 2);

f0 = NaN(numFrames, 1);

end
