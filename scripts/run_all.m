%% RUN_ALL  Reproduce every result in the report from raw audio, in one command.
%   >> cd scripts
%   >> run_all
%
%   Stages:
%     1. File list + label mapping + split      (make_file_list)
%     2. Feature extraction, cached to disk      (build_dataset)
%     3. Train MLP on all features               (train_model)
%     4. Test-set evaluation                     (evaluate_model)
%     5. Feature-group ablation                  (train_model on subsets)
%     6. Robustness vs SNR under fading          (run_robustness)
%
%   OWNER: Role C

clear; clc; close all;
setup_paths();
cfg = get_config();
rng(cfg.seed);

%% 1. File list
fprintf('\n== 1. Building file list ==\n');
T = make_file_list(cfg);
disp(groupsummary(T, {'split', 'label'}));

%% 2. Features (cached in data/processed)
fprintf('\n== 2. Extracting features ==\n');
splits = ["train", "val", "test"];
D = struct();
for s = splits
    cacheFile = fullfile(cfg.paths.processed, "features_" + s + ".mat");
    if isfile(cacheFile) && ~cfg.forceRebuild
        fprintf('  %s: loading cache %s\n', s, cacheFile);
        S = load(cacheFile, 'X', 'y');
    else
        idx = T.split == s;
        doAug = (s == "train") && cfg.augment.enable;
        fprintf('  %s: %d files (augment = %d)\n', s, nnz(idx), doAug);
        [S.X, S.y] = build_dataset(T.path(idx), T.label(idx), doAug, T.start(idx));
        X = S.X; y = S.y; %#ok<NASGU>
        save(cacheFile, 'X', 'y');
    end
    D.(s) = S;
end

%% 3. Train on all features
fprintf('\n== 3. Training MLP ==\n');
model = train_model(D.train.X, D.train.y, D.val.X, D.val.y, cfg);
save(fullfile(cfg.paths.models, 'model_all.mat'), 'model');

%% 4. Evaluate
fprintf('\n== 4. Test-set evaluation ==\n');
evaluate_model(model, D.test.X, D.test.y, "all_features", cfg);

%% 5. Ablation: which feature group carries the information?
fprintf('\n== 5. Ablation ==\n');
groups = fieldnames(cfg.featGroups);
abl = table('Size', [numel(groups) 3], ...
    'VariableTypes', {'string', 'double', 'double'}, ...
    'VariableNames', {'Features', 'Accuracy', 'MacroF1'});
for g = 1:numel(groups)
    idx = cfg.featGroups.(groups{g});
    if all(std(D.train.X(:, idx)) == 0)
        fprintf('  %-6s: skipped (still stubbed - all zeros)\n', groups{g});
        abl(g, :) = {string(groups{g}), NaN, NaN};
        continue
    end
    mdl = train_model(D.train.X, D.train.y, D.val.X, D.val.y, cfg, idx);
    met = evaluate_model(mdl, D.test.X, D.test.y, "only_" + groups{g}, cfg);
    abl(g, :) = {string(groups{g}), 100*met.accuracy, met.macroF1};
end
disp(abl);
writetable(abl, fullfile(cfg.paths.tables, 'ablation.csv'));

%% 6. Robustness
fprintf('\n== 6. Robustness under fading + AWGN ==\n');
testIdx = T.split == "test";
R = run_robustness(model, T.path(testIdx), T.label(testIdx), cfg, T.start(testIdx));
disp(R);

fprintf('\nDone. Figures -> results/figures, tables -> results/tables\n');
