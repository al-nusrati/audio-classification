function model = train_model(Xtrain, ytrain, Xval, yval, cfg, featCols)
% TRAIN_MODEL trains the MLP classifier on standardised features.
% featCols (optional) selects a subset of the 36 columns, used for the
% ablation. The mean and standard deviation are calculated from the
% training set only, so no information from the test set is used.
% Owner: Jawad (Role C)

if nargin < 5 || isempty(cfg)
    cfg = get_config();
end
if nargin < 6 || isempty(featCols)
    featCols = 1:size(Xtrain, 2);
end

Xtrain = Xtrain(:, featCols);
Xval = Xval(:, featCols);

% Standardise every column: zero mean and unit standard deviation
mu = mean(Xtrain, 1);
sigma = std(Xtrain, 0, 1);
sigma(sigma == 0) = 1;          % columns that are still all zeros (stubs)

Ztrain = (Xtrain - mu) ./ sigma;
Zval = (Xval - mu) ./ sigma;

% MLP with ReLU hidden layers, stops early when validation loss stops improving
rng(cfg.seed);
net = fitcnet(Ztrain, ytrain, ...
    'LayerSizes', cfg.mlpLayers, ...
    'Activations', 'relu', ...
    'Lambda', cfg.mlpLambda, ...
    'IterationLimit', cfg.mlpMaxIter, ...
    'ValidationData', {Zval, yval}, ...
    'ValidationPatience', cfg.mlpPatience, ...
    'Standardize', false);

model.net = net;
model.mu = mu;
model.sigma = sigma;
model.featCols = featCols;

end
