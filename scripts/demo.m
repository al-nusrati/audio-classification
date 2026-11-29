function demo(filePath, channel, snr)
% DEMO classifies one clip and shows its waveform, spectrogram, MFCCs and
% class scores. Used for the presentation and the viva.
%   demo                            opens a file picker
%   demo('clip.wav')                classifies the clean clip
%   demo('clip.wav', 'rayleigh', 5) corrupts the clip first, then classifies it
% Needs results/models/model_all.mat, which run_all creates.
% Owner: Jawad (Role C)

setup_paths();
cfg = get_config();

% Load the trained model
modelFile = fullfile(cfg.modelsDir, 'model_all.mat');
if ~isfile(modelFile)
    error('No trained model found. Run run_all first.');
end
S = load(modelFile, 'model');
model = S.model;

% Choose a file if none was given
if nargin < 1 || isempty(filePath)
    [fileName, folder] = uigetfile({'*.wav;*.flac;*.mp3;*.ogg', 'Audio files'});
    if isequal(fileName, 0)
        return;
    end
    filePath = fullfile(folder, fileName);
end

% Read the clip, optionally pass it through a channel
[x, Fs] = prep_audio(filePath);
condition = 'clean';
if nargin >= 3
    x = add_channel_noise(x, channel, cfg.nakagamiM, snr);
    condition = sprintf('%s, SNR = %d dB', channel, snr);
end

% Classify
f = extract_features(x, Fs, cfg);
[yPred, scores] = predict_model(model, f);

% Time vector and MFCCs for plotting
t = (0:length(x)-1) / Fs;
M = mfcc_extract(apply_filter(x, Fs, cfg.preFilter), Fs);

figure('Name', 'Audio Classification Demo');

subplot(2,2,1);
plot(t, x);
grid on;
xlabel('Time (seconds)');
ylabel('Amplitude');
title('Waveform');

subplot(2,2,2);
spectrogram(x, hamming(cfg.winLen), cfg.winLen - cfg.hopLen, 512, Fs, 'yaxis');
title('Spectrogram');

subplot(2,2,3);
imagesc(M);
axis xy;
colorbar;
xlabel('Frame');
ylabel('MFCC index');
title('MFCCs');

subplot(2,2,4);
bar(scores);
set(gca, 'XTickLabel', cfg.classNames);
ylim([0 1]);
grid on;
ylabel('Probability');
title('Class scores');

sgtitle(['Prediction: ', cfg.classNames{yPred}, ' (', condition, ')']);

% Print the result
disp(['File: ', filePath]);
disp(['Prediction: ', cfg.classNames{yPred}]);
for c = 1:length(cfg.classNames)
    fprintf('  %-7s %.3f\n', cfg.classNames{c}, scores(c));
end

% Play the clip
sound(x, Fs);

end
