function T = make_file_list(cfg)
%MAKE_FILE_LIST  Scan data/raw, map source classes to {Speech, Music, Noise}, split.
%   T = make_file_list(cfg)
%
%   OUTPUT: table with columns
%     path   (string)       full path to audio file
%     label  (categorical)  Speech | Music | Noise
%     source (string)       "UrbanSound8K" | "MUSAN"
%     split  (string)       "train" | "val" | "test"
%
%   Expected layout:
%     data/raw/UrbanSound8K/...  (Kaggle download: UrbanSound8K.csv + fold1..fold10)
%     data/raw/musan/{speech,music,noise}/...   (optional, if instructor approves)
%
%   OWNER: Role C

    rng(cfg.seed);
    T = table();

    usRoot = fullfile(cfg.paths.raw, 'UrbanSound8K');
    if isfolder(usRoot)
        T = [T; urbansound_list(usRoot, cfg)];
    end

    muRoot = fullfile(cfg.paths.raw, 'musan');
    if isfolder(muRoot)
        T = [T; musan_list(muRoot, cfg)];
    end

    if isempty(T)
        error('make_file_list:noData', ...
            'No dataset found. Put UrbanSound8K in %s (see README).', usRoot);
    end

    T.label = categorical(T.label, cfg.classNames);
    T = cap_classes(T, cfg);
end

% ------------------------------------------------------------------------
function T = urbansound_list(usRoot, cfg)
    csv = dir(fullfile(usRoot, '**', 'UrbanSound8K.csv'));
    if isempty(csv)
        error('make_file_list:noCsv', 'UrbanSound8K.csv not found under %s', usRoot);
    end
    meta = readtable(fullfile(csv(1).folder, csv(1).name), 'TextType', 'string');

    fold1 = dir(fullfile(usRoot, '**', 'fold1', '*.wav'));
    if isempty(fold1)
        error('make_file_list:noFolds', 'fold1/*.wav not found under %s', usRoot);
    end
    audioBase = fileparts(fold1(1).folder);          % folder that contains foldN

    n = height(meta);
    path  = fullfile(audioBase, "fold" + string(meta.fold), meta.slice_file_name);
    label = repmat("Noise", n, 1);
    label(meta.class == "street_music") = "Music";
    if cfg.useChildrenAsSpeech
        label(meta.class == "children_playing") = "Speech";
    end

    split = repmat("train", n, 1);
    split(ismember(meta.fold, cfg.usValFolds))  = "val";
    split(ismember(meta.fold, cfg.usTestFolds)) = "test";

    source = repmat("UrbanSound8K", n, 1);
    T = table(path, label, source, split);
end

% ------------------------------------------------------------------------
function T = musan_list(muRoot, cfg)
    map = {'speech', "Speech"; 'music', "Music"; 'noise', "Noise"};
    T = table();
    for k = 1:size(map, 1)
        files = dir(fullfile(muRoot, map{k, 1}, '**', '*.wav'));
        if isempty(files), continue; end
        n = numel(files);
        path = string(fullfile({files.folder}, {files.name})).';
        label = repmat(map{k, 2}, n, 1);

        r = rand(n, 1);                                  % random split per class
        split = repmat("train", n, 1);
        split(r >= cfg.musanSplit(1)) = "val";
        split(r >= sum(cfg.musanSplit(1:2))) = "test";

        source = repmat("MUSAN", n, 1);
        T = [T; table(path, label, source, split)]; %#ok<AGROW>
    end
end

% ------------------------------------------------------------------------
function T = cap_classes(T, cfg)
%CAP_CLASSES  Randomly subsample any (split, class) group above its cap.
    keep = true(height(T), 1);
    splits = ["train", "val", "test"];
    for s = splits
        cap = cfg.maxPerClass.(s);
        for c = string(cfg.classNames)
            idx = find(T.split == s & T.label == c);
            if numel(idx) > cap
                drop = idx(randperm(numel(idx), numel(idx) - cap));
                keep(drop) = false;
            end
        end
    end
    T = T(keep, :);
end
