function f0 = pitch_autocorr(x, Fs)
% PITCH_AUTOCORR estimates the pitch of every frame using autocorrelation.
% Output f0 is a numFrames x 1 column vector in Hz (398 x 1 for a 4 s clip).
% Unvoiced or silent frames are NaN.
% Owner: Rujman (Role B)
%
% STUB: returns NaN for every frame.
%
% TODO (Rujman): replace the stub with the loop below. The autocorrelation
% is a sum of products, written the same way as the manual convolution in
% Lab 5.
%   cfg = get_config();
%   frames = frame_signal(x, cfg.winLen, cfg.hopLen);
%   numFrames = size(frames, 2);
%   f0 = NaN(numFrames, 1);
%   minLag = round(Fs / 500);              % highest pitch searched: 500 Hz
%   maxLag = round(Fs / 50);               % lowest pitch searched: 50 Hz
%   for k = 1:numFrames
%       frame = frames(:, k);
%       r = zeros(1, maxLag + 1);
%       for lag = 0:maxLag
%           r(lag+1) = sum(frame(1:end-lag) .* frame(1+lag:end));
%       end
%       [peakValue, peakIndex] = max(r(minLag+1:maxLag+1));
%       bestLag = minLag + peakIndex - 1;
%       if r(1) > 0 && peakValue / r(1) > 0.3      % voiced decision
%           f0(k) = Fs / bestLag;
%       end
%   end

cfg = get_config();
frames = frame_signal(x, cfg.winLen, cfg.hopLen);
numFrames = size(frames, 2);

f0 = NaN(numFrames, 1);

end
