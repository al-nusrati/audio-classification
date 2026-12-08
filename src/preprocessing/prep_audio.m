
function [y, fs_out, info] = prep_audio(audio_input, fs_in)
% PREP_AUDIO
% Standardizes audio recordings for the classification project.
%
% Operations:
%   1. Audio loading
%   2. Stereo-to-mono conversion
%   3. Resampling to 16 kHz
%   4. Padding or trimming to 4 seconds
%   5. Peak amplitude normalization
%
% Inputs:
%   audio_input : Audio filename or audio samples
%   fs_in       : Original sampling rate (numeric input only)
%
% Outputs:
%   y           : Processed audio signal
%   fs_out      : Output sampling rate
%   info        : Preprocessing information

    %% Configuration

    fs_out = 16000;
    duration = 4;
    target_length = fs_out * duration;
    target_peak = 0.99;

    %% 1. Load audio

    if ischar(audio_input) || isstring(audio_input)

        [x, fs_in] = audioread(audio_input);

    elseif isnumeric(audio_input)

        if nargin < 2 || isempty(fs_in)
            error('Sampling frequency is required.');
        end

        x = audio_input;

    else
        error('Invalid audio input.');
    end

    %% Validate input

    if isempty(x) || ~isreal(x) || any(~isfinite(x(:)))
        error('Audio must contain finite real samples.');
    end

    if ~isscalar(fs_in) || ~isfinite(fs_in) || ...
            fs_in <= 0 || fs_in ~= round(fs_in)
        error('Invalid sampling frequency.');
    end

    x = double(x);

    if isvector(x)
        x = x(:);
    end

    %% Store original properties

    info.original_fs = fs_in;
    info.original_channels = size(x, 2);
    info.original_samples = size(x, 1);
    info.original_duration = size(x, 1) / fs_in;

    %% 2. Convert stereo to mono

    if size(x, 2) > 1
        x = mean(x, 2);
    end

    %% 3. Resample to 16 kHz

    if fs_in ~= fs_out

        common_factor = gcd(fs_in, fs_out);

        p = fs_out / common_factor;
        q = fs_in / common_factor;

        x = resample(x, p, q);

    end

    info.samples_after_resampling = length(x);

    %% 4. Adjust duration to exactly 4 seconds

    if length(x) < target_length

        x(end+1:target_length) = 0;
        info.length_action = 'zero-padded';

    elseif length(x) > target_length

        x = x(1:target_length);
        info.length_action = 'trimmed';

    else

        info.length_action = 'unchanged';

    end

    %% 5. Normalize amplitude

    peak = max(abs(x));

    if peak > 0
        x = (target_peak / peak) * x;
    end

    %% Final output

    y = x;

    info.output_fs = fs_out;
    info.output_samples = length(y);
    info.output_duration = length(y) / fs_out;

    info.peak_before_normalization = peak;
    info.peak_after_normalization = max(abs(y));

    info.is_silent = (peak == 0);

end
