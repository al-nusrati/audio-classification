function f0 = pitch_autocorr(x, fs)
%PITCH_AUTOCORR  Frame-wise fundamental frequency via autocorrelation.
%   f0 = pitch_autocorr(x, fs)
%
%   OUTPUT (contract): numFrames x 1 column vector of f0 in Hz,
%                      NaN for unvoiced / silent frames.
%
%   OWNER: Role B
%   STATUS: STUB - returns all NaN.
%   TODO(Role B):
%     cfg = get_config();
%     Fr  = frame_signal(x, cfg.winLen, cfg.hopLen);
%     For each frame: r(k) = sum x(n) x(n+k); search the peak for lags matching
%     50-500 Hz (lag = fs/f); f0 = fs / bestLag.
%     Voicing decision: frame energy threshold AND r(bestLag)/r(0) > ~0.3.
%     Note: frame length 400 samples supports lags down to 40 Hz at 16 kHz.

    cfg = get_config();
    numFrames = floor((numel(x) - cfg.winLen) / cfg.hopLen) + 1;
    f0 = NaN(numFrames, 1); %#ok<*INUSD>
end
