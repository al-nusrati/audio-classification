
function features = time_features(x, fs, frameDuration, hopDuration)
% TIME_FEATURES
% Extracts time-domain features from an audio signal.
%
% Features:
%   1. Zero Crossing Rate (ZCR)
%   2. Root Mean Square (RMS)
%   3. Short-Time Energy
%
% Inputs:
%   x             : Mono audio signal
%   fs            : Sampling frequency
%   frameDuration : Frame duration in seconds (default 0.025)
%   hopDuration   : Hop duration in seconds (default 0.010)
%
% Output:
%   features      : Structure containing feature sequences

    %% 1. Default configuration

    if nargin < 3 || isempty(frameDuration)
        frameDuration = 0.025;
    end

    if nargin < 4 || isempty(hopDuration)
        hopDuration = 0.010;
    end

    %% 2. Validate input

    if isempty(x) || ~isnumeric(x) || ~isreal(x) || ...
            any(~isfinite(x(:)))
        error('Input audio must contain finite real samples.');
    end

    if ~isscalar(fs) || ~isfinite(fs) || fs <= 0
        error('Invalid sampling frequency.');
    end

    if ~isscalar(frameDuration) || frameDuration <= 0 || ...
            ~isscalar(hopDuration) || hopDuration <= 0 || ...
            hopDuration > frameDuration

        error('Invalid frame or hop duration.');

    end

    x = double(x(:));

    %% 3. Calculate frame parameters

    frameLength = round(frameDuration * fs);
    hopLength = round(hopDuration * fs);

    if length(x) < frameLength
        error('Audio must contain at least one complete frame.');
    end

    %% 4. Calculate number of frames

    numFrames = floor((length(x) - frameLength) / hopLength) + 1;

    %% 5. Initialize feature arrays

    zcr = zeros(numFrames, 1);
    rms = zeros(numFrames, 1);
    energy = zeros(numFrames, 1);

    frameTime = zeros(numFrames, 1);

    %% 6. Extract features frame by frame

    for k = 1:numFrames

        % Determine frame boundaries
        startIndex = (k - 1) * hopLength + 1;
        endIndex = startIndex + frameLength - 1;

        % Extract current frame
        frame = x(startIndex:endIndex);

        % Zero Crossing Rate
        signs = sign(frame);

        zcr(k) = sum(abs(diff(signs))) / (2 * frameLength);

        % Root Mean Square
        rms(k) = sqrt(mean(frame.^2));

        % Short-Time Energy
        energy(k) = sum(frame.^2);

        % Time at the center of current frame
        frameTime(k) = ...
            ((startIndex + endIndex) / 2 - 1) / fs;

    end

    %% 7. Return feature information

    features.zcr = zcr;
    features.rms = rms;
    features.energy = energy;

    features.frame_time = frameTime;

    features.frame_length = frameLength;
    features.hop_length = hopLength;

    features.frame_duration = frameDuration;
    features.hop_duration = hopDuration;

    features.num_frames = numFrames;
    features.fs = fs;

end