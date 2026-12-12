function cfg = get_config()
% GET_CONFIG returns every shared setting of the project in one struct.
% Every file reads its settings from here, so change a value only after
% telling the group.
% Owner: Jawad (Role C)

%% Signal format
cfg.Fs = 16000;                          % sampling frequency (Hz)
cfg.duration = 4;                        % clip length (seconds)
cfg.N = cfg.Fs * cfg.duration;           % samples per clip = 64000

%% Framing
cfg.winLen = round(0.025 * cfg.Fs);      % 25 ms window = 400 samples
cfg.hopLen = round(0.010 * cfg.Fs);      % 10 ms hop = 160 samples
cfg.numFrames = floor((cfg.N - cfg.winLen) / cfg.hopLen) + 1;   % 398 frames

%% Features
cfg.numMFCC = 13;
cfg.featDim = 36;
cfg.mfccCols = 1:26;                     % MFCC mean (13) and std (13)
cfg.timeCols = 27:32;                    % ZCR, RMS and energy, mean and std
cfg.pitchCols = 33:36;                   % f0 mean, f0 std, voiced ratio, f0 range
cfg.preFilter = 'hpf';                   % filter applied before feature extraction
cfg.filterMethod = 'Butterworth';        % 'Butterworth' or 'FIR' (design_filters, Musab)
cfg.pitchMethod = 'autocorr';            % 'autocorr' or 'cepstrum'

%% Classes (label 1 = Speech, 2 = Music, 3 = Noise)
cfg.classNames = {'Speech', 'Music', 'Noise'};

%% Dataset
cfg.useChildrenAsSpeech = false;         % set to true only if MUSAN is not used
cfg.excludeUSClasses = {'children_playing'};   % ambiguous class (human voices), left out
cfg.musanSegPerFile = 5;                 % 4 s windows taken from each MUSAN file
cfg.usTrainFolds = 1:8;                  % UrbanSound8K folds for training
cfg.usValFolds = 9;                      % UrbanSound8K fold for validation
cfg.usTestFolds = 10;                    % UrbanSound8K fold for testing
cfg.musanSplit = [0.8 0.1 0.1];          % train, val, test fractions of MUSAN files
cfg.maxTrain = 2000;                     % maximum clips per class in each split
cfg.maxVal = 300;
cfg.maxTest = 300;
cfg.forceRebuild = false;                % true = ignore saved feature files

%% Augmentation (training set only)
cfg.augEnable = true;
cfg.augSemitones = [-2 2];               % pitch shifts
cfg.augSNR = 20;                         % AWGN level (dB)
cfg.augMaxShift = 0.5;                   % maximum time shift (seconds)

%% MLP classifier
cfg.mlpLayers = [64 32];                 % hidden layer sizes
cfg.mlpLambda = 1e-4;                    % regularisation strength
cfg.mlpMaxIter = 1000;
cfg.mlpPatience = 10;                    % early stopping on the validation set

%% Robustness test
cfg.channelModels = {'awgn', 'rayleigh', 'nakagami'};
cfg.nakagamiM = 2;
cfg.snrList = [0 5 10 15 20 30];         % dB
cfg.robustMaxFiles = 300;

cfg.seed = 42;

%% Folders
rootDir = fileparts(fileparts(mfilename('fullpath')));
cfg.rootDir = rootDir;
cfg.rawDir = fullfile(rootDir, 'data', 'raw');
cfg.processedDir = fullfile(rootDir, 'data', 'processed');
cfg.figuresDir = fullfile(rootDir, 'results', 'figures');
cfg.tablesDir = fullfile(rootDir, 'results', 'tables');
cfg.modelsDir = fullfile(rootDir, 'results', 'models');

end
