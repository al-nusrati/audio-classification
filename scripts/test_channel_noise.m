
clc;
clear;
close all;

%% Project paths
project_root = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(project_root, 'src')));

%% Load and preprocess audio
filename = fullfile(project_root, 'data', 'raw', 'speech.mp3');

[x, fs] = prep_audio(filename);

fprintf('Audio loaded successfully.\n');
fprintf('Sampling frequency: %d Hz\n', fs);
fprintf('Number of samples: %d\n', length(x));

%% Channel configuration
channel_types = {'AWGN', 'Rayleigh', 'Nakagami'};
snr_values = [0, 5, 10, 20];

rng(7);  % Reproducible test results

%% Test all channel models
results = struct();

for k = 1:length(channel_types)

    channel = channel_types{k};

    fprintf('\n====================================\n');
    fprintf('Testing %s channel\n', channel);
    fprintf('====================================\n');

    [y, info] = add_channel_noise(x, fs, channel, 10);

    results.(channel).audio = y;
    results.(channel).info = info;

    fprintf('Requested SNR: %.2f dB\n', info.requested_snr_db);
    fprintf('Measured SNR:  %.2f dB\n', info.measured_snr_db);
    fprintf('Input power:   %.6f\n', info.input_power);
    fprintf('Output power:  %.6f\n', mean(y.^2));

    assert(all(isfinite(y)), 'Output contains invalid samples.');
    assert(abs(info.measured_snr_db - 10) < 0.01, ...
        'Measured SNR does not match requested SNR.');

end

disp('All channel model tests passed!');

%% Test different SNR values for each channel
fprintf('\nTesting different SNR values...\n');

snr_results = zeros(length(channel_types), length(snr_values));

for k = 1:length(channel_types)

    for j = 1:length(snr_values)

        [~, info] = add_channel_noise( ...
            x, fs, channel_types{k}, snr_values(j));

        snr_results(k,j) = info.measured_snr_db;

        assert(abs(info.measured_snr_db - snr_values(j)) < 0.01, ...
            'SNR verification failed.');

    end
end

%% Display SNR results
snr_table = array2table(snr_results, ...
    'VariableNames', {'SNR_0dB', 'SNR_5dB', 'SNR_10dB', 'SNR_20dB'}, ...
    'RowNames', channel_types);

disp(snr_table);


%% Plot original and channel outputs
fig1 = figure('Name', 'Channel Noise Comparison');

t = (0:length(x)-1) / fs;

subplot(4,1,1);
plot(t, x);
title('Original Audio');
ylabel('Amplitude');
grid on;

for k = 1:length(channel_types)

    channel = channel_types{k};
    y = results.(channel).audio;

    subplot(4,1,k+1);
    plot(t, y);
    title([channel ' Channel (10 dB SNR)']);
    ylabel('Amplitude');
    grid on;

end

xlabel('Time (seconds)');
sgtitle('Audio Under Different Channel Conditions');

%% Plot fading gains
fig2 = figure('Name', 'Channel Fading Gains');

subplot(2,1,1);
plot(t, results.Rayleigh.info.fading_gain);
title('Rayleigh Fading Gain');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
plot(t, results.Nakagami.info.fading_gain);
title('Nakagami Fading Gain');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid on;

sgtitle('Time-Varying Channel Fading');

%% Save figures
figure_dir = fullfile(project_root, 'results', 'figures');

if ~exist(figure_dir, 'dir')
    mkdir(figure_dir);
end

exportgraphics(fig1, ...
    fullfile(figure_dir, 'channel_noise_comparison.png'));

exportgraphics(fig2, ...
    fullfile(figure_dir, 'channel_fading_gains.png'));

fprintf('\nChannel test figures saved successfully.\n');