function pf = pitch_features(f0)
% PITCH_FEATURES summarises a pitch track into four numbers.
% Output pf is a 1 x 4 row vector:
%   [f0_mean f0_std voiced_ratio f0_range]
% calculated over the voiced frames only. If no frame is voiced, pf = [0 0 0 0].
% Owner: Rujman (Role B)
%
% STUB: returns zeros(1, 4).
%
% TODO (Rujman): replace the stub with
%   voiced = f0(~isnan(f0));
%   if isempty(voiced)
%       pf = [0 0 0 0];
%   else
%       voicedRatio = length(voiced) / length(f0);
%       pf = [mean(voiced) std(voiced) voicedRatio max(voiced) - min(voiced)];
%   end
%
% Why it helps: speech has a medium voiced ratio with a gliding pitch,
% music has steady pitch levels, noise is mostly unvoiced.

pf = zeros(1, 4);

end
