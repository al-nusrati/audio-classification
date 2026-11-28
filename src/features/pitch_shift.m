function y = pitch_shift(x, fs, semitones)
%PITCH_SHIFT  Shift the pitch of a signal without changing its duration.
%   y = pitch_shift(x, fs, semitones)      e.g. semitones = +2 or -2
%
%   OUTPUT (contract): y has the same size as x. Used by augment.m (Role C).
%
%   OWNER: Role B
%   STATUS: STUB - returns x unchanged.
%   TODO(Role B):
%     Simple method: ratio = 2^(semitones/12);
%       resample by 1/ratio (changes pitch AND length), then time-stretch back
%       (phase vocoder / OLA) to the original length.
%     Allowed to compare with built-in shiftPitch (Audio Toolbox) for validation,
%     but the report should explain the algorithm.

    y = x; %#ok<*INUSD>
end
