
clc;
clear;
close all;

%% 1. Project paths

project_root = fileparts(fileparts(mfilename('fullpath')));

addpath(genpath(fullfile(project_root, 'src')));

raw_dir = fullfile(project_root, 'data', 'raw');
output_root = fullfile(project_root, 'data', 'processed', ...
                       'channel_dataset');

if ~exist(output_root, 'dir')
    mkdir(output_root);
end

%% 2. Dataset configuration

% Explicit mapping between audio files and their class labels
audio_files = {
    'speech.mp3',      'speech';
    'bambo-flute.mp3', 'music';
    'noise.mp3',       'noise'
};

channel_types = {'AWGN', 'Rayleigh', 'Nakagami'};

snr_values = [0, 5, 10, 20];

% Reproducible random channel generation
rng(42);

%% 3. Create a unique output directory

run_name = ['run_' datestr(now, 'yyyymmdd_HHMMSS')];

output_dir = fullfile(output_root, run_name);

mkdir(output_dir);

fprintf('====================================\n');
fprintf('CHANNEL DATASET GENERATION\n');
fprintf('====================================\n');

fprintf('Output directory: %s\n', output_dir);

%% 4. Initialize dataset manifest

manifest = table( ...
    strings(0,1), ...
    strings(0,1), ...
    strings(0,1), ...
    zeros(0,1), ...
    zeros(0,1), ...
    'VariableNames', ...
    {'FilePath', 'Class', 'Channel', 'SNR_dB', 'SamplingRate'});

%% 5. Process each original recording

for i = 1:size(audio_files, 1)

    filename = audio_files{i, 1};
    class_name = audio_files{i, 2};

    input_file = fullfile(raw_dir, filename);

    if ~isfile(input_file)
        error('Audio file not found: %s', input_file);
    end

    fprintf('\nProcessing: %s (%s)\n', filename, class_name);

    %% Preprocess original audio

    [x, fs] = prep_audio(input_file);

    class_dir = fullfile(output_dir, class_name);

    if ~exist(class_dir, 'dir')
        mkdir(class_dir);
    end

    %% Save clean recording

    clean_file = fullfile(class_dir, 'clean.wav');

    audiowrite(clean_file, x, fs);

    manifest = [manifest; table( ...
        string(fullfile(class_name, 'clean.wav')), ...
        string(class_name), ...
        "Clean", ...
        NaN, ...
        fs, ...
        'VariableNames', manifest.Properties.VariableNames)];

    fprintf('  Saved clean recording.\n');

    %% Generate channel-affected recordings

    for j = 1:length(channel_types)

        channel = channel_types{j};

        for k = 1:length(snr_values)

            snr = snr_values(k);

            %% Apply channel model

            [y, info] = add_channel_noise( ...
                x, fs, channel, snr);

            %% Generate output filename

            output_filename = sprintf('%s_%ddB.wav', ...
                                      channel, snr);

            output_file = fullfile(class_dir, output_filename);

            %% Save generated audio

            audiowrite(output_file, y, fs);

            %% Add recording to manifest

            relative_path = fullfile(class_name, output_filename);

            new_row = table( ...
                string(relative_path), ...
                string(class_name), ...
                string(channel), ...
                snr, ...
                fs, ...
                'VariableNames', manifest.Properties.VariableNames);

            manifest = [manifest; new_row];

            fprintf('  %-10s | SNR: %2d dB | Measured: %.2f dB\n', ...
                    channel, snr, info.measured_snr_db);

        end
    end
end

%% 6. Save dataset manifest

manifest_file = fullfile(output_dir, 'dataset_manifest.csv');

writetable(manifest, manifest_file);

%% 7. Display dataset summary

fprintf('\n====================================\n');
fprintf('DATASET GENERATION COMPLETE\n');
fprintf('====================================\n');

fprintf('Total recordings: %d\n', height(manifest));

fprintf('Speech recordings: %d\n', ...
    sum(manifest.Class == "speech"));

fprintf('Music recordings: %d\n', ...
    sum(manifest.Class == "music"));

fprintf('Noise recordings: %d\n', ...
    sum(manifest.Class == "noise"));

fprintf('\nManifest saved at:\n%s\n', manifest_file);

disp('All channel datasets generated successfully!');