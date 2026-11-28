function R = run_robustness(model, testFiles, testLabels, cfg, testStarts)
%RUN_ROBUSTNESS  Accuracy vs SNR for each channel model (AWGN, Rayleigh, Nakagami-m).
%   R = run_robustness(model, testFiles, testLabels, cfg)
%   R = run_robustness(model, testFiles, testLabels, cfg, testStarts)
%
%   Corrupts each TEST clip with add_channel_noise (Role A), re-extracts features
%   and measures accuracy. Saves:
%     results/tables/robustness.csv
%     results/figures/robustness_snr.png
%
%   OWNER: Role C

    if nargin < 4, cfg = get_config(); end
    rng(cfg.seed);

    testFiles = string(testFiles);
    if nargin < 5 || isempty(testStarts), testStarts = zeros(numel(testFiles), 1); end
    if numel(testFiles) > cfg.robustMaxFiles          % keep runtime sane
        pick = randperm(numel(testFiles), cfg.robustMaxFiles);
        testFiles  = testFiles(pick);
        testLabels = testLabels(pick);
        testStarts = testStarts(pick);
    end

    % load clean signals once
    n = numel(testFiles);
    sigs = cell(n, 1);
    for i = 1:n
        sigs{i} = prep_audio(testFiles(i), testStarts(i));
    end
    fs = cfg.fs;

    % while fading is stubbed it warns on every call: let each warning show
    % once (probe below), then silence it for the thousands of real calls
    for m = 1:numel(cfg.channelModels)
        [~] = add_channel_noise(sigs{1}, cfg.channelModels{m}, cfg.nakagamiM, 20);
    end
    warnState = warning('off', 'add_channel_noise:stub');
    cleanup = onCleanup(@() warning(warnState)); %#ok<NASGU>

    models = cfg.channelModels;
    snrs   = cfg.snrList;
    acc    = zeros(numel(models), numel(snrs));

    for m = 1:numel(models)
        param = [];
        if strcmpi(models{m}, 'nakagami'), param = cfg.nakagamiM; end
        for s = 1:numel(snrs)
            X = zeros(n, cfg.featDim);
            for i = 1:n
                xn = add_channel_noise(sigs{i}, models{m}, param, snrs(s));
                X(i, :) = extract_features(xn, fs, cfg);
            end
            yhat = predict_model(model, X);
            acc(m, s) = mean(yhat == testLabels);
            fprintf('  [robustness] %-9s SNR %3d dB -> acc %.2f %%\n', ...
                models{m}, snrs(s), 100*acc(m, s));
        end
    end

    % table
    R = array2table(100 * acc, 'VariableNames', "SNR_" + string(snrs) + "dB", ...
        'RowNames', models);
    writetable(R, fullfile(cfg.paths.tables, 'robustness.csv'), 'WriteRowNames', true);

    % figure
    fig = figure('Visible', 'off');
    hold on; grid on;
    for m = 1:numel(models)
        plot(snrs, 100 * acc(m, :), '-o', 'LineWidth', 1.5, 'DisplayName', models{m});
    end
    xlabel('SNR (dB)'); ylabel('Accuracy (%)');
    title('Classifier robustness under fading + AWGN');
    legend('Location', 'southeast');
    exportgraphics(fig, fullfile(cfg.paths.figures, 'robustness_snr.png'), 'Resolution', 200);
    close(fig);
end
