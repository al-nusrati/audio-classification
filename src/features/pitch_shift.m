function y = pitch_shift(x, Fs, semitones)
% PITCH_SHIFT changes the pitch of a signal without changing its length.
% semitones = +2 raises the pitch by two semitones, -2 lowers it.
% y has the same size as x. Used by augment.m for data augmentation.
% Owner: Rujman (Role B)
%
% STUB: returns x unchanged.
%
% TODO (Rujman): Lab 7 Part D showed that playing audio at 1.5*Fs makes it
% higher and shorter. The same idea with resampling:
%   ratio = 2^(semitones / 12);
%   [p, q] = rat(1 / ratio);
%   shifted = resample(x, p, q);      % pitch changes, length changes too
% Then stretch the result back to length(x) without changing the pitch
% (overlap-add or a phase vocoder) and explain the method in the report.
% The built-in shiftPitch (Audio Toolbox) can be used to check the result.

y = x;

end
