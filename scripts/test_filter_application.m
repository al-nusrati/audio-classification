
%% FILTER APPLICATION TEST

clc;
clear;
close all;

%% 1. Project paths

project_root = fileparts(fileparts(mfilename('fullpath')));

addpath(genpath(fullfile(project_root, 'src')));

%% 2. Load and preprocess audio

filename = fullfile(project_root, ...
                    'data', 'raw', 'speech.mp3');

[x, fs] = prep_audio(filename);

fprintf('Audio loaded and preprocessed.\n');
fprintf('Sampling frequency: %d Hz\n', fs);
fprintf('Number of samples: %d\n', length(x));

%% 3. Design filters

filters = design_filters(fs, false);

%% 4. Define filter configurations

filter_names = {'LPF', 'HPF', 'BPF'};
methods = {'Butterworth', 'FIR'};

%% 5. Spectrogram configuration

window = hamming(512);
overlap = 384;
nfft = 1024;

t = (0:length(x)-1) / fs;

%% 6. Apply all six filters

for i = 1:length(filter_names)

    for j = 1:length(methods)

        filter_type = filter_names{i};
        method = methods{j};

        fprintf('\nApplying %s %s filter...\n', ...
                method, filter_type);

        %% Apply filter

        [y, info] = apply_filter( ...
            x, filters, filter_type, method);

        disp(info);

        %% Create comparison figure

        figure('Name', [method ' ' filter_type]);

        % Original waveform
        subplot(2,2,1);

        plot(t, x);
        title('Original Audio');
        xlabel('Time (seconds)');
        ylabel('Amplitude');
        grid on;

        % Filtered waveform
        subplot(2,2,2);

        plot(t, y);
        title([method ' ' filter_type ' Output']);
        xlabel('Time (seconds)');
        ylabel('Amplitude');
        grid on;

        % Original spectrogram
        subplot(2,2,3);

        spectrogram(x, window, overlap, nfft, fs, 'yaxis');
        title('Original Spectrogram');

        % Filtered spectrogram
        subplot(2,2,4);

        spectrogram(y, window, overlap, nfft, fs, 'yaxis');
        title([method ' ' filter_type ' Spectrogram']);

        sgtitle([method ' ' filter_type ...
                 ' - Before and After Filtering']);

        %% Save figure

        figure_name = sprintf('%s_%s_comparison.png', ...
                              filter_type, method);

        figure_path = fullfile(project_root, ...
            'results', 'figures', figure_name);

        exportgraphics(gcf, figure_path);

        fprintf('Figure saved: %s\n', figure_path);

    end

end

disp('All six filter application tests completed!');