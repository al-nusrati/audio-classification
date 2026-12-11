function [X, y] = build_dataset(filePaths, labels, doAugment, starts)
% BUILD_DATASET turns a list of audio files into a feature matrix.
%   filePaths : cell array of file paths (numFiles x 1)
%   labels    : 1 = Speech, 2 = Music, 3 = Noise (numFiles x 1)
%   doAugment : true adds the augmented copies (training set only)
%   starts    : start time (s) of the 4 s window in each file, default 0
%   X         : one row of 36 features per clip
%   y         : label of each row
% Owner: Jawad (Role C)

numFiles = length(filePaths);

if nargin < 3 || isempty(doAugment)
    doAugment = false;
end
if nargin < 4 || isempty(starts)
    starts = zeros(numFiles, 1);
end

cfg = get_config();

% Pre-allocate (original + 2 pitch shifts + noise + time shift = 5 copies)
if doAugment
    numCopies = 1 + length(cfg.augSemitones) + 2;
else
    numCopies = 1;
end
X = zeros(numFiles * numCopies, cfg.featDim);
y = zeros(numFiles * numCopies, 1);

row = 0;
numFailed = 0;
tic;

for i = 1:numFiles
    try
        [x, Fs] = load_audio_clip(filePaths{i}, starts(i));
    catch
        numFailed = numFailed + 1;
        fprintf('  Skipping %s (could not be read)\n', filePaths{i});
        continue;
    end

    signals = {x};
    if doAugment
        signals = [signals, augment(x, Fs, cfg)];
    end

    for k = 1:length(signals)
        row = row + 1;
        X(row, :) = extract_features(signals{k}, Fs, cfg);
        y(row) = labels(i);
    end

    if mod(i, 200) == 0 || i == numFiles
        fprintf('  %d / %d clips done (%.0f s)\n', i, numFiles, toc);
    end
end

% Remove unused rows (from skipped files)
X = X(1:row, :);
y = y(1:row);

if numFailed > 0
    fprintf('  %d clips could not be read and were skipped.\n', numFailed);
end

end
