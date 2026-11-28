function cfg = get_config()
%GET_CONFIG  Single source of truth for every shared constant in the project.
%   cfg = get_config()
%
%   OWNER: Role C (ML + Repo). Change values here ONLY after telling the team,
%   because every module (A, B, C) reads from this struct.

    % ---------------- Signal format (contract) ----------------
    cfg.fs        = 16000;                 % Hz, all audio resampled to this
    cfg.duration  = 4;                     % s, every clip padded/trimmed to this
    cfg.N         = cfg.fs * cfg.duration; % samples per clip (64000)

    % ---------------- Framing (contract) ----------------
    cfg.winLen    = round(0.025 * cfg.fs); % 25 ms -> 400 samples
    cfg.hopLen    = round(0.010 * cfg.fs); % 10 ms -> 160 samples
    cfg.numFrames = floor((cfg.N - cfg.winLen) / cfg.hopLen) + 1;  % 398

    % ---------------- Features (contract) ----------------
    cfg.numMFCC   = 13;
    cfg.featGroups.mfcc  = 1:26;           % [mean(13) std(13)]
    cfg.featGroups.time  = 27:32;          % [zcr_mu zcr_sd rms_mu rms_sd en_mu en_sd]
    cfg.featGroups.pitch = 33:36;          % [f0_mean f0_std voiced_ratio f0_range]
    cfg.featDim   = 36;
    cfg.preFilter = 'hpf';                 % filter applied before feature extraction
    cfg.pitchMethod = 'autocorr';          % 'autocorr' | 'cepstrum'

    % ---------------- Classes ----------------
    cfg.classNames = {'Speech', 'Music', 'Noise'};

    % ---------------- Dataset ----------------
    cfg.useChildrenAsSpeech = false;       % true only if MUSAN is NOT available
    cfg.musanSegPerFile = 5;               % MUSAN files are minutes long -> take up to
                                           % 5 evenly spaced 4 s windows per file
    cfg.usTrainFolds = 1:8;                % UrbanSound8K fold-based split (no leakage)
    cfg.usValFolds   = 9;
    cfg.usTestFolds  = 10;
    cfg.musanSplit   = [0.8 0.1 0.1];      % random split for MUSAN files
    cfg.maxPerClass  = struct('train', 2000, 'val', 300, 'test', 300);  % caps imbalance
    cfg.forceRebuild = false;              % true -> ignore cached feature files

    % ---------------- Augmentation (train split only) ----------------
    cfg.augment.enable    = true;
    cfg.augment.semitones = [-2 2];
    cfg.augment.snr       = 20;            % dB, AWGN augmentation
    cfg.augment.maxShift  = 0.5;           % s, random circular time shift

    % ---------------- Model ----------------
    cfg.mlp.layers   = [64 32];
    cfg.mlp.lambda   = 1e-4;
    cfg.mlp.maxIter  = 1000;
    cfg.mlp.patience = 10;

    % ---------------- Robustness test ----------------
    cfg.channelModels = {'awgn', 'rayleigh', 'nakagami'};
    cfg.nakagamiM     = 2;
    cfg.snrList       = [0 5 10 15 20 30];
    cfg.robustMaxFiles = 300;

    % ---------------- Misc ----------------
    cfg.seed = 42;

    % ---------------- Paths ----------------
    root = fileparts(fileparts(mfilename('fullpath')));
    cfg.paths.root      = root;
    cfg.paths.raw       = fullfile(root, 'data', 'raw');
    cfg.paths.processed = fullfile(root, 'data', 'processed');
    cfg.paths.figures   = fullfile(root, 'results', 'figures');
    cfg.paths.tables    = fullfile(root, 'results', 'tables');
    cfg.paths.models    = fullfile(root, 'results', 'models');
end
