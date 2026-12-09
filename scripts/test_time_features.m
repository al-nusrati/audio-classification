
%% TIME-DOMAIN FEATURE EXTRACTION TEST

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

fprintf('Audio loaded successfully.\n');

%% 3. Extract time-domain features

features = time_features(x, fs);

%% 4. Display feature information

fprintf('\nFeature extraction results:\n');

fprintf('Sampling frequency: %d Hz\n', fs);
fprintf('Frame length: %d samples\n', features.frame_length);
fprintf('Hop length: %d samples\n', features.hop_length);
fprintf('Number of frames: %d\n', features.num_frames);

fprintf('\nAverage ZCR: %.4f\n', mean(features.zcr));
fprintf('Average RMS: %.4f\n', mean(features.rms));
fprintf('Average Energy: %.4f\n', mean(features.energy));

%% 5. Plot original audio

t = (0:length(x)-1) / fs;

figure('Name', 'Time Domain Features');

subplot(4,1,1);

plot(t, x);

title('Original Audio Signal');
xlabel('Time (seconds)');
ylabel('Amplitude');
grid on;

%% 6. Plot ZCR

subplot(4,1,2);

plot(features.frame_time, features.zcr);

title('Zero Crossing Rate');
xlabel('Time (seconds)');
ylabel('ZCR');
grid on;

%% 7. Plot RMS

subplot(4,1,3);

plot(features.frame_time, features.rms);

title('Root Mean Square');
xlabel('Time (seconds)');
ylabel('RMS');
grid on;

%% 8. Plot Energy

subplot(4,1,4);

plot(features.frame_time, features.energy);

title('Short-Time Energy');
xlabel('Time (seconds)');
ylabel('Energy');
grid on;

sgtitle('Time-Domain Feature Extraction');

%% 9. Save figure

figure_file = fullfile(project_root, ...
    'results', 'figures', 'time_domain_features.png');

exportgraphics(gcf, figure_file);

fprintf('\nFeature plots saved successfully!\n');

%% 10. Verify outputs

assert(all(isfinite(features.zcr)));
assert(all(isfinite(features.rms)));
assert(all(isfinite(features.energy)));

assert(all(features.zcr >= 0));
assert(all(features.rms >= 0));
assert(all(features.energy >= 0));

disp('All time-domain feature tests passed!');