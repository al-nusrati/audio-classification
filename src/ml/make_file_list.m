function list = make_file_list(cfg)
% MAKE_FILE_LIST finds every clip in data/raw and gives it a label and a split.
% list.path   : cell array of file paths
% list.start  : start time (s) of the 4 s window in each file
% list.label  : 1 = Speech, 2 = Music, 3 = Noise
% list.split  : cell array, 'train', 'val' or 'test'
% list.source : cell array, 'UrbanSound8K' or 'MUSAN'
% Owner: Jawad (Role C)

rng(cfg.seed);

list.path = {};
list.start = [];
list.label = [];
list.split = {};
list.source = {};

usDir = fullfile(cfg.rawDir, 'UrbanSound8K');
if isfolder(usDir)
    list = add_urbansound(list, usDir, cfg);
end

muDir = fullfile(cfg.rawDir, 'musan');
if isfolder(muDir)
    list = add_musan(list, muDir, cfg);
end

if isempty(list.path)
    error('No dataset found. Put UrbanSound8K in %s', usDir);
end

list = cap_classes(list, cfg);

end


function list = add_urbansound(list, usDir, cfg)
% ADD_URBANSOUND adds the UrbanSound8K clips, split by their fold number.
% Classes listed in cfg.excludeUSClasses are left out.
% Clips cut from the same recording are always in the same fold, so using
% the folds keeps training and test clips separate.

csvFile = dir(fullfile(usDir, '**', 'UrbanSound8K.csv'));
if isempty(csvFile)
    error('UrbanSound8K.csv not found in %s', usDir);
end
meta = readtable(fullfile(csvFile(1).folder, csvFile(1).name), 'VariableNamingRule', 'preserve');

fold1 = dir(fullfile(usDir, '**', 'fold1', '*.wav'));
if isempty(fold1)
    error('fold1 folder with .wav files not found in %s', usDir);
end
audioDir = fileparts(fold1(1).folder);     % folder that contains fold1 to fold10

for i = 1:height(meta)
    fold = meta.fold(i);
    className = meta.class{i};

    % Skip classes that are left out of the dataset
    if any(strcmp(className, cfg.excludeUSClasses))
        continue;
    end

    % Label
    if strcmp(className, 'street_music')
        label = 2;
    elseif strcmp(className, 'children_playing') && cfg.useChildrenAsSpeech
        label = 1;
    else
        label = 3;
    end

    % Split
    if any(fold == cfg.usValFolds)
        split = 'val';
    elseif any(fold == cfg.usTestFolds)
        split = 'test';
    else
        split = 'train';
    end

    list.path{end+1, 1} = fullfile(audioDir, sprintf('fold%d', fold), meta.slice_file_name{i});
    list.start(end+1, 1) = 0;
    list.label(end+1, 1) = label;
    list.split{end+1, 1} = split;
    list.source{end+1, 1} = 'UrbanSound8K';
end

end


function list = add_musan(list, muDir, cfg)
% ADD_MUSAN adds 4 s windows from MUSAN speech, music and noise files.
% The split is chosen once per file, so all windows of one recording stay
% in the same split.

folderNames = {'speech', 'music', 'noise'};      % labels 1, 2, 3

for c = 1:3
    files = dir(fullfile(muDir, folderNames{c}, '**', '*.wav'));
    fprintf('  MUSAN %s: %d files\n', folderNames{c}, length(files));

    for i = 1:length(files)
        r = rand;
        if r < cfg.musanSplit(1)
            split = 'train';
        elseif r < cfg.musanSplit(1) + cfg.musanSplit(2)
            split = 'val';
        else
            split = 'test';
        end

        filePath = fullfile(files(i).folder, files(i).name);
        try
            info = audioinfo(filePath);
        catch
            continue;
        end

        starts = musan_windows(info.Duration, cfg.duration, cfg.musanSegPerFile);

        for s = 1:length(starts)
            list.path{end+1, 1} = filePath;
            list.start(end+1, 1) = starts(s);
            list.label(end+1, 1) = c;
            list.split{end+1, 1} = split;
            list.source{end+1, 1} = 'MUSAN';
        end
    end
end

end


function starts = musan_windows(fileDuration, winDuration, maxWindows)
% MUSAN_WINDOWS returns up to maxWindows evenly spaced window start times.
% A file shorter than one window gives a single window at 0 (padded later).

numFit = floor(fileDuration / winDuration);

if numFit < 1
    starts = 0;
else
    numWindows = min(maxWindows, numFit);
    starts = linspace(0, fileDuration - winDuration, numWindows);
    starts = floor(starts * 100) / 100;
end

end


function list = cap_classes(list, cfg)
% CAP_CLASSES randomly removes clips from any class that has more clips
% than the limit for its split, so one class cannot dominate training.

splitNames = {'train', 'val', 'test'};
caps = [cfg.maxTrain cfg.maxVal cfg.maxTest];
keep = true(length(list.path), 1);

for s = 1:3
    for c = 1:3
        idx = find(strcmp(list.split, splitNames{s}) & list.label == c);
        if length(idx) > caps(s)
            order = randperm(length(idx));
            dropIdx = idx(order(caps(s)+1:end));
            keep(dropIdx) = false;
        end
    end
end

list.path = list.path(keep);
list.start = list.start(keep);
list.label = list.label(keep);
list.split = list.split(keep);
list.source = list.source(keep);

end