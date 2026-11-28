function M = mfcc_extract(x, fs)
%MFCC_EXTRACT  Mel-frequency cepstral coefficients.
%   M = mfcc_extract(x, fs)
%
%   OUTPUT (contract): cfg.numMFCC x numFrames matrix (13 x 398 for a 4 s clip).
%
%   OWNER: Role B
%   STATUS: PLACEHOLDER - wraps built-in mfcc() (Audio Toolbox) so Role C can
%           train a baseline now. Must be replaced by a from-scratch version.
%   TODO(Role B): implement by hand
%     1. Fr = frame_signal(x, winLen, hopLen)
%     2. Apply Hamming window to each frame
%     3. |FFT|^2 (NFFT = 512) -> power spectrum
%     4. Mel filterbank (~26-40 triangular filters, mel = 2595*log10(1 + f/700))
%     5. log of filterbank energies
%     6. DCT -> keep first 13 coefficients
%     Validate: correlation with built-in mfcc() should be high; put the
%     comparison plot in the report.

    cfg = get_config();
    win = hamming(cfg.winLen, 'periodic');
    C = mfcc(x, fs, ...
        'Window', win, ...
        'OverlapLength', cfg.winLen - cfg.hopLen, ...
        'NumCoeffs', cfg.numMFCC, ...
        'LogEnergy', 'Ignore');          % numFrames x numMFCC
    M = C.';                             % numMFCC x numFrames
end
