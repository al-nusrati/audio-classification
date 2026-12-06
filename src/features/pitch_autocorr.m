function f0 = pitch_autocorr(x, Fs)
% PITCH_AUTOCORR estimates the pitch of every frame using autocorrelation.
% Output f0 is a numFrames x 1 column vector in Hz (398 x 1 for a 4 s clip).
% Unvoiced or silent frames are NaN.
% Owner: Rujman (Role B)
%
% Autocorrelation of one frame:
%   r(lag) = sum over n of frame(n) * frame(n + lag)
% It is a sum of products, written as a for loop like the manual
% convolution of Lab 5. A periodic frame with period T samples gives a
% peak at lag = T, so the pitch is f0 = Fs / T.

cfg = get_config();
frames = frame_signal(x, cfg.winLen, cfg.hopLen);
numFrames = size(frames, 2);

f0 = NaN(numFrames, 1);

minLag = round(Fs / 500);            % highest pitch searched: 500 Hz (32 samples)
maxLag = round(Fs / 50);             % lowest pitch searched: 50 Hz (320 samples)
voicedThreshold = 0.3;               % peak must be at least 30% of r(0)
silenceThreshold = 1e-4;             % frames with less energy are silent

for k = 1:numFrames
    frame = frames(:, k);
    frame = frame - mean(frame);     % remove DC so it does not add a false peak

    % Silent frame: skip it (also saves time)
    if sum(frame .^ 2) < silenceThreshold
        continue;
    end

    % Autocorrelation for lags 0 to maxLag
    r = zeros(1, maxLag + 1);
    for lag = 0:maxLag
        r(lag + 1) = sum(frame(1:end-lag) .* frame(1+lag:end));
    end

    % Strongest peak inside the allowed pitch range
    [peakValue, peakIndex] = max(r(minLag+1:maxLag+1));
    bestLag = minLag + peakIndex - 1;

    % Voiced decision: the peak must be strong compared with r(0)
    if r(1) > 0 && peakValue / r(1) > voicedThreshold
        f0(k) = Fs / bestLag;
    end
end

end
