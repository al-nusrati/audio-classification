function pf = pitch_features(f0)
% PITCH_FEATURES summarises a pitch track into four numbers.
% Output pf is a 1 x 4 row vector:
%   [f0_mean f0_std voiced_ratio f0_range]
% calculated over the voiced frames only. If no frame is voiced, pf = [0 0 0 0].
% Owner: Rujman (Role B)
%
% Why it helps: speech has a medium voiced ratio with a gliding pitch,
% music has steady pitch levels, noise is mostly unvoiced.

f0 = f0(:);

% Keep only the voiced frames (unvoiced frames are NaN)
voiced = f0(~isnan(f0));

if isempty(voiced)
    pf = [0 0 0 0];
    return;
end

voicedRatio = length(voiced) / length(f0);
f0Mean = mean(voiced);
f0Std = std(voiced);
f0Range = max(voiced) - min(voiced);

pf = [f0Mean f0Std voicedRatio f0Range];

end
