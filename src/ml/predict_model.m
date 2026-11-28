function [labels, scores] = predict_model(model, X)
%PREDICT_MODEL  Predict class labels for a full-width feature matrix.
%   [labels, scores] = predict_model(model, X)
%   X must have cfg.featDim columns; model.featIdx picks the subset it was trained on.
%
%   OWNER: Role C

    Z = (X(:, model.featIdx) - model.mu) ./ model.sd;
    [labels, scores] = predict(model.net, Z);
end
