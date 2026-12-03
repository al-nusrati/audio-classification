clear; clc; close all;
% analyze_errors: shows which noise clips the model mistakes for music
% Needs run_all to have been run first (saved features and trained model)
% Owner: Jawad (Role C)

setup_paths();
cfg = get_config();

%% Load the test set, the trained model and the file list
list = make_file_list(cfg);
load(fullfile(cfg.processedDir, 'features_test.mat'), 'X', 'y');
S = load(fullfile(cfg.modelsDir, 'model_all.mat'));
model = S.model;
yPred = predict_model(model, X);
testIdx = find(strcmp(list.split, 'test'));

%% Count UrbanSound8K noise clips predicted as Music, by original class
% UrbanSound8K file names are fsID-classID-occurrence-slice.wav
usClasses = {'air_conditioner', 'car_horn', 'children_playing', 'dog_bark', 'drilling', ...
             'engine_idling', 'gun_shot', 'jackhammer', 'siren', 'street_music'};
counts = zeros(1, 10);

for i = 1:length(testIdx)
    if y(i) == 3 && yPred(i) == 2 && strcmp(list.source{testIdx(i)}, 'UrbanSound8K')
        [~, fileName] = fileparts(list.path{testIdx(i)});
        parts = strsplit(fileName, '-');
        classID = str2double(parts{2});
        counts(classID + 1) = counts(classID + 1) + 1;
    end
end

%% Print results
disp('UrbanSound8K noise clips predicted as Music:');
for k = 1:10
    if counts(k) > 0
        fprintf('  %-18s %d\n', usClasses{k}, counts(k));
    end
end

musanErrors = sum(y == 3 & yPred == 2 & strcmp(list.source(testIdx), 'MUSAN'));
fprintf('MUSAN noise clips predicted as Music: %d\n', musanErrors);