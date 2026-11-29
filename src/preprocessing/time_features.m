function tf = time_features(x, Fs)
% TIME_FEATURES calculates the time-domain features of one clip.
% Output tf is a 1 x 6 row vector:
%   [zcr_mean zcr_std rms_mean rms_std energy_mean energy_std]
% Owner: Musab (Role A)
%
% STUB: returns zeros(1, 6).
%
% TODO (Musab): replace the stub with the frame loop below.
%   cfg = get_config();
%   frames = frame_signal(x, cfg.winLen, cfg.hopLen);
%   numFrames = size(frames, 2);
%   zcr = zeros(1, numFrames);
%   rmsValue = zeros(1, numFrames);
%   energy = zeros(1, numFrames);
%   for k = 1:numFrames
%       frame = frames(:, k);
%       zcr(k) = sum(abs(diff(sign(frame)))) / (2 * length(frame));
%       rmsValue(k) = sqrt(mean(frame.^2));
%       energy(k) = sum(frame.^2);
%   end
%   tf = [mean(zcr) std(zcr) mean(rmsValue) std(rmsValue) mean(energy) std(energy)];
%
% For the report, plot zcr and energy against frame time for one speech,
% one music and one noise clip.

tf = zeros(1, 6);

end
