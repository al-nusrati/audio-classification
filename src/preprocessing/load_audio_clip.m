
function [y, fs_out, info] = load_audio_clip(filePath, startTime)
% LOAD_AUDIO_CLIP
% Loads a 4-second segment from an audio file.
%
% Inputs:
%   filePath  : Audio file path
%   startTime : Segment start time in seconds (default 0)
%
% Outputs:
%   y         : Preprocessed 4-second mono audio
%   fs_out    : Output sampling frequency (16 kHz)
%   info      : Preprocessing information

    if nargin < 2 || isempty(startTime)
        startTime = 0;
    end

    if ~isscalar(startTime) || ~isfinite(startTime) || startTime < 0
        error('Start time must be a non-negative finite value.');
    end

    % Read the original recording
    [audio, fs_in] = audioread(filePath);

    % Convert start time from seconds to sample index
    startSample = floor(startTime * fs_in) + 1;

    if startSample > size(audio, 1)
        error('Start time is beyond the end of the recording.');
    end

    % Extract up to four seconds
    segmentLength = round(4 * fs_in);
    endSample = min(startSample + segmentLength - 1, size(audio, 1));

    segment = audio(startSample:endSample, :);

    % Apply the project's standard preprocessing
    [y, fs_out, info] = prep_audio(segment, fs_in);

    info.source_file = filePath;
    info.segment_start_time = startTime;
end