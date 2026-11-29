clear; clc; close all;
% Signals and Systems Lab - Semester Project
% Audio Classification: Speech, Music and Noise
% run_all: reproduces every result from the raw audio
% Owner: Jawad (Role C)

setup_paths();
cfg = get_config();
rng(cfg.seed);

%% 1. File list
disp('1. Building file list');
list = make_file_list(cfg);

splitNames = {'train', 'val', 'test'};
fprintf('\n%-8s %8s %8s %8s\n', 'Split', 'Speech', 'Music', 'Noise');
for s = 1:3
    inSplit = strcmp(list.split, splitNames{s});
    fprintf('%-8s %8d %8d %8d\n', splitNames{s}, ...
        sum(inSplit & list.label == 1), ...
        sum(inSplit & list.label == 2), ...
        sum(inSplit & list.label == 3));
end

%% 2. Features (saved in data/processed and reused on later runs)
disp(' ');
disp('2. Extracting features');
for s = 1:3
    splitName = splitNames{s};
    cacheFile = fullfile(cfg.processedDir, ['features_' splitName '.mat']);

    if isfile(cacheFile) && ~cfg.forceRebuild
        fprintf('  %s: loading saved features\n', splitName);
        load(cacheFile, 'X', 'y');
    else
        idx = strcmp(list.split, splitName);
        doAugment = strcmp(splitName, 'train') && cfg.augEnable;
        fprintf('  %s: %d clips (augmentation = %d)\n', splitName, sum(idx), doAugment);
        [X, y] = build_dataset(list.path(idx), list.label(idx), doAugment, list.start(idx));
        save(cacheFile, 'X', 'y');
    end

    if s == 1
        Xtrain = X;  ytrain = y;
    elseif s == 2
        Xval = X;    yval = y;
    else
        Xtest = X;   ytest = y;
    end
end

%% 3. Train the MLP on all 36 features
disp(' ');
disp('3. Training MLP');
model = train_model(Xtrain, ytrain, Xval, yval, cfg);
save(fullfile(cfg.modelsDir, 'model_all.mat'), 'model');

%% 4. Evaluate on the test set
disp(' ');
disp('4. Test set evaluation');
metrics = evaluate_model(model, Xtest, ytest, 'all_features', cfg);

%% 5. Ablation: train on one feature group at a time
disp(' ');
disp('5. Ablation');
groupNames = {'mfcc', 'time', 'pitch'};
groupCols = {cfg.mfccCols, cfg.timeCols, cfg.pitchCols};
ablationAcc = NaN(1, 3);
ablationF1 = NaN(1, 3);

for g = 1:3
    cols = groupCols{g};
    if all(std(Xtrain(:, cols)) == 0)
        fprintf('  %s: skipped (features are still all zeros)\n', groupNames{g});
        continue;
    end
    groupModel = train_model(Xtrain, ytrain, Xval, yval, cfg, cols);
    groupMetrics = evaluate_model(groupModel, Xtest, ytest, ['only_' groupNames{g}], cfg);
    ablationAcc(g) = groupMetrics.accuracy;
    ablationF1(g) = groupMetrics.macroF1;
end

fileID = fopen(fullfile(cfg.tablesDir, 'ablation.csv'), 'w');
fprintf(fileID, 'Features,Accuracy,MacroF1\n');
fprintf(fileID, 'all,%.2f,%.4f\n', 100 * metrics.accuracy, metrics.macroF1);
for g = 1:3
    fprintf(fileID, '%s,%.2f,%.4f\n', groupNames{g}, 100 * ablationAcc(g), ablationF1(g));
end
fclose(fileID);

%% 6. Robustness under fading and AWGN
disp(' ');
disp('6. Robustness test');
testIdx = strcmp(list.split, 'test');
robustAcc = run_robustness(model, list.path(testIdx), list.label(testIdx), list.start(testIdx), cfg);

disp(' ');
disp('Done. Figures are in results/figures, tables are in results/tables.');
