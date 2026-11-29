function [yPred, scores] = predict_model(model, X)
% PREDICT_MODEL predicts the class of every row of X (36 columns).
% It standardises X with the training mean and standard deviation and
% uses only the columns the model was trained on.
%   yPred  : predicted label, 1 = Speech, 2 = Music, 3 = Noise
%   scores : probability of each class
% Owner: Jawad (Role C)

Z = (X(:, model.featCols) - model.mu) ./ model.sigma;
[yPred, scores] = predict(model.net, Z);

end
