function f0 = pitch_cepstrum(x, fs)
%PITCH_CEPSTRUM  Frame-wise fundamental frequency via the real cepstrum.
%   f0 = pitch_cepstrum(x, fs)
%
%   OUTPUT (contract): numFrames x 1 column vector of f0 in Hz, NaN if unvoiced.
%                      Same length as pitch_autocorr so they can be compared.
%
%   OWNER: Role B
%   STATUS: STUB - returns all NaN.
%   TODO(Role B):
%     For each windowed frame: c = real(ifft(log(abs(fft(frame)) + eps)));
%     search the quefrency range matching 50-500 Hz; peak quefrency q -> f0 = fs/q.
%     Compare against pitch_autocorr on synthetic tones with known f0
%     (clean and noisy) -> accuracy + robustness table for the report.

    cfg = get_config();
    numFrames = floor((numel(x) - cfg.winLen) / cfg.hopLen) + 1;
    f0 = NaN(numFrames, 1); %#ok<*INUSD>
end
