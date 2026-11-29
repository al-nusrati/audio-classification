function M = mfcc_extract(x, Fs)
% MFCC_EXTRACT calculates the mel-frequency cepstral coefficients of a clip.
% Output M is a 13 x numFrames matrix (13 x 398 for a 4 s clip).
% Owner: Rujman (Role B)
%
% TEMPORARY: uses the built-in mfcc (Audio Toolbox) so the classifier can
% be trained now. It must be replaced by our own implementation.
%
% TODO (Rujman): implement it step by step
%   cfg = get_config();
%   frames = frame_signal(x, cfg.winLen, cfg.hopLen);
%   numFrames = size(frames, 2);
%   w = hamming(cfg.winLen);
%   NFFT = 512;
%   melBank = (build a 26 x (NFFT/2+1) triangular filterbank,
%              mel = 2595*log10(1 + f/700))
%   M = zeros(cfg.numMFCC, numFrames);
%   for k = 1:numFrames
%       frame = frames(:, k) .* w;                  % 1. window
%       spectrum = abs(fft(frame, NFFT)).^2;        % 2. power spectrum
%       spectrum = spectrum(1:NFFT/2+1);
%       melEnergy = melBank * spectrum;             % 3. mel filterbank
%       logEnergy = log(melEnergy + eps);           % 4. log
%       c = dct(logEnergy);                         % 5. DCT
%       M(:, k) = c(1:cfg.numMFCC);                 % 6. keep 13
%   end
% Compare the result with the built-in mfcc on the same clip for the report.

cfg = get_config();
w = hamming(cfg.winLen, 'periodic');

coeffs = mfcc(x, Fs, ...
    'Window', w, ...
    'OverlapLength', cfg.winLen - cfg.hopLen, ...
    'NumCoeffs', cfg.numMFCC, ...
    'LogEnergy', 'Ignore');

M = coeffs';          % numFrames x 13  ->  13 x numFrames

end
