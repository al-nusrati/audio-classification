function accuracy = run_robustness(model, filePaths, labels, starts, cfg)
% RUN_ROBUSTNESS measures accuracy against SNR for every channel model
% (AWGN, Rayleigh, Nakagami-m). Each test clip is corrupted with
% add_channel_noise (Musab), its features are extracted again and it is
% classified with the trained model.
%   accuracy : numModels x numSNR matrix (0 to 1)
% Saves results/tables/robustness.csv and results/figures/robustness_snr.png
% Owner: Jawad (Role C)

if nargin < 5
    cfg = get_config();
end
rng(cfg.seed);

% Use a random subset of the test clips to keep the run time reasonable
numFiles = length(filePaths);
if numFiles > cfg.robustMaxFiles
    order = randperm(numFiles, cfg.robustMaxFiles);
    filePaths = filePaths(order);
    labels = labels(order);
    starts = starts(order);
    numFiles = cfg.robustMaxFiles;
end

% Load the clean clips once
cleanSignals = cell(numFiles, 1);
for i = 1:numFiles
    [cleanSignals{i}, ~] = load_audio_clip(filePaths{i}, starts(i));
end
Fs = cfg.Fs;

numModels = length(cfg.channelModels);
numSNR = length(cfg.snrList);
accuracy = zeros(numModels, numSNR);

for m = 1:numModels
    channel = cfg.channelModels{m};
    for s = 1:numSNR
        snr = cfg.snrList(s);

        X = zeros(numFiles, cfg.featDim);
        for i = 1:numFiles
        [noisy, channelInfo] = add_channel_noise( ...
                                cleanSignals{i}, Fs, channel, snr, cfg.nakagamiM);
            X(i, :) = extract_features(noisy, Fs, cfg);
        end

        yPred = predict_model(model, X);
        accuracy(m, s) = mean(yPred == labels);

        fprintf('  %-9s SNR = %2d dB   accuracy = %.2f %%\n', channel, snr, 100 * accuracy(m, s));
    end
end

% Save the table
fileID = fopen(fullfile(cfg.tablesDir, 'robustness.csv'), 'w');
fprintf(fileID, 'Channel');
for s = 1:numSNR
    fprintf(fileID, ',SNR_%ddB', cfg.snrList(s));
end
fprintf(fileID, '\n');
for m = 1:numModels
    fprintf(fileID, '%s', cfg.channelModels{m});
    for s = 1:numSNR
        fprintf(fileID, ',%.2f', 100 * accuracy(m, s));
    end
    fprintf(fileID, '\n');
end
fclose(fileID);

% Plot accuracy against SNR
fig = figure('Visible', 'off');
for m = 1:numModels
    plot(cfg.snrList, 100 * accuracy(m, :), 'o-', 'LineWidth', 1.5);
    hold on;
end
grid on;
xlabel('SNR (dB)');
ylabel('Accuracy (%)');
title('Classifier Accuracy under Fading and AWGN');
legend(cfg.channelModels, 'Location', 'southeast');
hold off;
saveas(fig, fullfile(cfg.figuresDir, 'robustness_snr.png'));
close(fig);

end
