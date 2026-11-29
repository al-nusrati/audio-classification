function frames = frame_signal(x, winLen, hopLen)
% FRAME_SIGNAL splits a signal into overlapping frames.
% Each column of frames is one frame of winLen samples. The start of each
% frame moves forward by hopLen samples.
% Shared by time_features, the pitch functions and MFCC, so all of them
% use exactly the same frames (398 frames for a 4 s clip).
% Owner: Jawad (Role C)

x = x(:);
numFrames = floor((length(x) - winLen) / hopLen) + 1;

if numFrames < 1
    error('Signal is shorter than one frame.');
end

frames = zeros(winLen, numFrames);

for k = 1:numFrames
    startIndex = (k - 1) * hopLen + 1;
    endIndex = startIndex + winLen - 1;
    frames(:, k) = x(startIndex:endIndex);
end

end
