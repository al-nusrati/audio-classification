function [X, y] = build_dataset(fileList, labels, doAugment, starts)
%BUILD_DATASET  Turn a list of audio files into a feature matrix.
%   [X, y] = build_dataset(fileList, labels)
%   [X, y] = build_dataset(fileList, labels, doAugment)
%   [X, y] = build_dataset(fileList, labels, doAugment, starts)
%
%   fileList : string array / cellstr of paths (N x 1)
%   labels   : categorical (N x 1)
%   starts   : start time (s) of the 4 s window in each file (N x 1), default 0
%   X        : M x cfg.featDim  (M = N, or more if augmented)
%   y        : M x 1 categorical
%
%   OWNER: Role C

    if nargin < 3 || isempty(doAugment), doAugment = false; end
    fileList = string(fileList);
    n = numel(fileList);
    if nargin < 4 || isempty(starts), starts = zeros(n, 1); end
    cfg = get_config();

    Xc = cell(n, 1);
    yc = cell(n, 1);
    nFail = 0;
    tStart = tic;

    for i = 1:n
        try
            [x, fs] = prep_audio(fileList(i), starts(i));
        catch ME
            nFail = nFail + 1;
            warning('build_dataset:read', 'Skipping %s (%s)', fileList(i), ME.message);
            continue
        end

        sigs = {x};
        if doAugment
            sigs = [sigs, augment(x, fs, cfg)]; %#ok<AGROW>
        end

        F = zeros(numel(sigs), cfg.featDim);
        for k = 1:numel(sigs)
            F(k, :) = extract_features(sigs{k}, fs, cfg);
        end
        Xc{i} = F;
        yc{i} = repmat(labels(i), numel(sigs), 1);

        if mod(i, 200) == 0 || i == n
            fprintf('  [build_dataset] %d / %d clips  (%.0f s)\n', i, n, toc(tStart));
        end
    end

    X = vertcat(Xc{:});
    y = vertcat(yc{:});
    if nFail > 0
        fprintf('  [build_dataset] %d clips failed to load and were skipped.\n', nFail);
    end
end
