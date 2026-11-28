function model = train_model(Xtr, ytr, Xval, yval, cfg, featIdx)
%TRAIN_MODEL  Train an MLP classifier (fitcnet) on standardised features.
%   model = train_model(Xtr, ytr, Xval, yval, cfg)
%   model = train_model(Xtr, ytr, Xval, yval, cfg, featIdx)   % feature subset (ablation)
%
%   OUTPUT: struct
%     .net      ClassificationNeuralNetwork
%     .mu, .sd  standardisation stats (computed on TRAIN only -> no leakage)
%     .featIdx  columns of X used
%     .classes  class order
%
%   Needs: Statistics and Machine Learning Toolbox (R2021a+).
%   OWNER: Role C

    if nargin < 5 || isempty(cfg), cfg = get_config(); end
    if nargin < 6 || isempty(featIdx), featIdx = 1:size(Xtr, 2); end

    Xtr  = Xtr(:, featIdx);
    Xval = Xval(:, featIdx);

    mu = mean(Xtr, 1);
    sd = std(Xtr, 0, 1);
    sd(sd == 0) = 1;                     % constant columns (e.g. stubbed features)

    Ztr  = (Xtr  - mu) ./ sd;
    Zval = (Xval - mu) ./ sd;

    rng(cfg.seed);
    net = fitcnet(Ztr, ytr, ...
        'LayerSizes',         cfg.mlp.layers, ...
        'Activations',        'relu', ...
        'Lambda',             cfg.mlp.lambda, ...
        'IterationLimit',     cfg.mlp.maxIter, ...
        'ValidationData',     {Zval, yval}, ...
        'ValidationPatience', cfg.mlp.patience, ...
        'Standardize',        false, ...
        'Verbose',            0);

    model.net     = net;
    model.mu      = mu;
    model.sd      = sd;
    model.featIdx = featIdx;
    model.classes = categories(ytr);
end
