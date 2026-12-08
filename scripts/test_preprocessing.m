
%% AUDIO PREPROCESSING TEST

clc;
clear;
close all;

%% 1. Set project paths

project_root = fileparts(fileparts(mfilename('fullpath')));

addpath(genpath(fullfile(project_root, 'src')));

%% 2. Load original audio

filename = fullfile(project_root, ...
                    'data', 'raw', 'bambo-flute.mp3');

[x_original, fs_original] = audioread(filename);

fprintf('Original sampling rate: %d Hz\n', fs_original);
fprintf('Original channels: %d\n', size(x_original, 2));
fprintf('Original duration: %.2f seconds\n', ...
        size(x_original, 1) / fs_original);

%% 3. Preprocess audio

[y, fs, info] = prep_audio(filename);

%% 4. Display preprocessing information

disp('Preprocessing information:');
disp(info);

%% 5. Verify requirements

assert(fs == 16000);
assert(length(y) == 64000);
assert(size(y, 2) == 1);
assert(max(abs(y)) <= 0.990001);

disp('All preprocessing tests passed!');


%% 6. Save processed audio with original filename

[~, audio_name, ~] = fileparts(filename);

output_dir = fullfile(project_root, 'data', 'processed');

output_file = fullfile(output_dir, ...
                       [audio_name, '_processed.wav']);

% Avoid overwriting an existing processed file
counter = 1;

while isfile(output_file)

    output_file = fullfile(output_dir, ...
        sprintf('%s_processed_%d.wav', audio_name, counter));

    counter = counter + 1;

end

audiowrite(output_file, y, fs);

fprintf('Processed audio saved to:\n%s\n', output_file);

%% 7. Plot original and processed signals

% Original audio converted to mono for comparison
x_mono = mean(x_original, 2);

t_original = (0:length(x_mono)-1) / fs_original;
t_processed = (0:length(y)-1) / fs;

figure('Name', 'Audio Preprocessing');

subplot(2,1,1);

plot(t_original, x_mono);
title('Original Audio Signal');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid on;

subplot(2,1,2);

plot(t_processed, y);
title('Preprocessed Audio Signal');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid on;

sgtitle('Audio Preprocessing: Before and After');

%% 8. Save figure

figure_file = fullfile(project_root, ...
                       'results', 'figures', ...
                       'preprocessing_before_after.png');

exportgraphics(gcf, figure_file);

fprintf('Comparison figure saved successfully!\n');
