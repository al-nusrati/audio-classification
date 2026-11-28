function F = frame_signal(x, winLen, hopLen)
%FRAME_SIGNAL  Split a signal into overlapping frames (shared utility).
%   F = frame_signal(x, winLen, hopLen)
%   x      : signal (vector)
%   F      : winLen x numFrames matrix, column k = k-th frame (no window applied)
%
%   OWNER: Role C. Used by Role A (time features) and Role B (pitch, MFCC) so
%   that every module agrees on frame count: floor((N - winLen)/hopLen) + 1.

    x = x(:);
    numFrames = floor((numel(x) - winLen) / hopLen) + 1;
    if numFrames < 1
        error('frame_signal:tooShort', 'Signal shorter than one frame.');
    end
    idx = (1:winLen).' + (0:numFrames-1) * hopLen;   % winLen x numFrames
    F = x(idx);
end
