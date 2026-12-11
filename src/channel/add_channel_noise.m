
function [y, info] = add_channel_noise(x, fs, channel_type, snr_db, fading_m, coherence_duration)
% ADD_CHANNEL_NOISE
% Simulates AWGN, Rayleigh fading, and Nakagami fading channels.
%
% Inputs:
%   x                 : Input mono audio signal
%   fs                : Sampling frequency in Hz
%   channel_type      : 'AWGN', 'Rayleigh', or 'Nakagami'
%   snr_db            : Desired SNR in dB
%   fading_m          : Nakagami shape parameter (default 2)
%   coherence_duration: Fading block duration in seconds (default 0.05)
%
% Outputs:
%   y    : Received audio signal
%   info : Channel parameters and measured signal information
%
% Notes:
%   - Fading gain is normalized to unit mean-square power.
%   - AWGN is added after fading.
%   - Output is not clipped or peak-normalized, so SNR is preserved.

    if nargin < 5 || isempty(fading_m)
        fading_m = 2;
    end

    if nargin < 6 || isempty(coherence_duration)
        coherence_duration = 0.05;
    end

    % Validate audio
    if isempty(x) || ~isnumeric(x) || ~isreal(x) || ...
            any(~isfinite(x(:))) || ~isvector(x)
        error('Input audio must be a finite, real, nonempty mono vector.');
    end

    % Validate sampling frequency
    if ~isscalar(fs) || ~isfinite(fs) || fs <= 0
        error('Sampling frequency must be positive.');
    end

    % Validate SNR
    if ~isscalar(snr_db) || ~isfinite(snr_db)
        error('SNR must be a finite scalar value.');
    end

    % Validate fading parameters
    if ~isscalar(fading_m) || ~isfinite(fading_m) || fading_m < 0.5
        error('Nakagami m must be greater than or equal to 0.5.');
    end

    if ~isscalar(coherence_duration) || ...
            ~isfinite(coherence_duration) || coherence_duration <= 0
        error('Coherence duration must be positive.');
    end

    x = double(x(:));

    input_power = mean(x.^2);

    if input_power == 0
        error('Cannot apply an SNR-based channel to silent audio.');
    end

    channel_type = upper(strtrim(char(channel_type)));

    if ~ismember(channel_type, {'AWGN', 'RAYLEIGH', 'NAKAGAMI'})
        error('Channel type must be AWGN, Rayleigh, or Nakagami.');
    end

    % Initialize fading gain
    fading_gain = ones(size(x));

    %% Generate fading
    if strcmp(channel_type, 'RAYLEIGH') || ...
            strcmp(channel_type, 'NAKAGAMI')

        block_length = max(1, round(coherence_duration * fs));

        num_blocks = ceil(length(x) / block_length) + 1;

        if strcmp(channel_type, 'RAYLEIGH')

            % Rayleigh amplitude with unit theoretical mean-square power
            fading_samples = sqrt( ...
                randn(num_blocks, 1).^2 + ...
                randn(num_blocks, 1).^2) / sqrt(2);

        else

            % Nakagami amplitude:
            % R = sqrt(Gamma(m, 1/m))
            fading_samples = sqrt(randg(fading_m, num_blocks, 1) ...
                                  / fading_m);
        end

        % Smoothly interpolate block fading samples
        block_positions = 1:num_blocks;
        sample_positions = 1 + (0:length(x)-1)' / block_length;

        fading_gain = interp1(block_positions, fading_samples, ...
                              sample_positions, 'linear');

        % Normalize the finite fading realization
        fading_gain = fading_gain / sqrt(mean(fading_gain.^2));
    end

    % Apply fading to the input signal
    faded_signal = x .* fading_gain;

    %% Add AWGN at the requested SNR
    signal_power = mean(faded_signal.^2);

    noise = randn(size(x));

    noise_power = mean(noise.^2);
    noise = noise / sqrt(noise_power);

    target_noise_power = signal_power / (10^(snr_db / 10));

    noise = noise * sqrt(target_noise_power);

    y = faded_signal + noise;

    %% Calculate actual SNR
    actual_noise = y - faded_signal;

    measured_noise_power = mean(actual_noise.^2);

    measured_snr = 10 * log10( ...
        signal_power / measured_noise_power);

    %% Return information
    info.channel_type = channel_type;
    info.requested_snr_db = snr_db;
    info.measured_snr_db = measured_snr;

    info.input_power = input_power;
    info.faded_signal_power = signal_power;
    info.noise_power = measured_noise_power;

    info.fading_gain = fading_gain;
    info.fading_m = fading_m;
    info.coherence_duration = coherence_duration;
    info.fs = fs;
    info.num_samples = length(y);

    info.fading_applied = ~strcmp(channel_type, 'AWGN');
end