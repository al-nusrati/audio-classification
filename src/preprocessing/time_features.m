function tf = time_features(x, fs)
%TIME_FEATURES  Frame-level time-domain features, summarised per clip.
%   tf = time_features(x, fs)
%
%   OUTPUT (contract): 1x6 row vector
%     [zcr_mean zcr_std rms_mean rms_std energy_mean energy_std]
%
%   OWNER: Role A
%   STATUS: STUB - returns zeros(1,6).
%   TODO(Role A):
%     cfg = get_config();
%     Fr  = frame_signal(x, cfg.winLen, cfg.hopLen);       % 400 x 398
%     ZCR    per frame: fraction of sign changes between consecutive samples
%     RMS    per frame: sqrt(mean(frame.^2))
%     Energy per frame: sum(frame.^2)
%     Then take mean and std across frames -> 6 numbers.
%     Report: plot ZCR / energy over time for one speech, music and noise clip.

    %#ok<*INUSD>
    tf = zeros(1, 6);
end
