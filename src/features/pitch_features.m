function pf = pitch_features(f0)
%PITCH_FEATURES  Summarise a frame-wise pitch track into clip-level features.
%   pf = pitch_features(f0)
%
%   OUTPUT (contract): 1x4 row vector
%     [f0_mean f0_std voiced_ratio f0_range]
%     computed over voiced frames only; if no voiced frames -> [0 0 0 0].
%
%   OWNER: Role B
%   STATUS: STUB - returns zeros(1,4).
%   TODO(Role B):
%     v = f0(~isnan(f0));
%     voiced_ratio = numel(v) / numel(f0);
%     Why it matters: speech has a moderate voiced ratio with a gliding f0,
%     music has stable f0 plateaus, noise is mostly unvoiced.

    pf = zeros(1, 4); %#ok<*INUSD>
end
