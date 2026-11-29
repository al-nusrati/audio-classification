function metrics = evaluate_model(model, X, y, name, cfg)
% EVALUATE_MODEL calculates accuracy, the confusion matrix and the
% precision, recall and F1 score of every class.
% Saves results/tables/metrics_<name>.csv and results/figures/confusion_<name>.png
% Owner: Jawad (Role C)

if nargin < 5
    cfg = get_config();
end
name = char(name);

yPred = predict_model(model, X);
numClasses = length(cfg.classNames);

% Confusion matrix: rows = true class, columns = predicted class
C = zeros(numClasses);
for i = 1:length(y)
    C(y(i), yPred(i)) = C(y(i), yPred(i)) + 1;
end

% Precision, recall and F1 of each class
precision = zeros(1, numClasses);
recall = zeros(1, numClasses);
f1 = zeros(1, numClasses);

for c = 1:numClasses
    TP = C(c, c);
    FP = sum(C(:, c)) - TP;
    FN = sum(C(c, :)) - TP;

    if TP + FP > 0
        precision(c) = TP / (TP + FP);
    end
    if TP + FN > 0
        recall(c) = TP / (TP + FN);
    end
    if precision(c) + recall(c) > 0
        f1(c) = 2 * precision(c) * recall(c) / (precision(c) + recall(c));
    end
end

accuracy = sum(diag(C)) / sum(C(:));

% Macro averages only over classes that appear in this set
support = sum(C, 2)';
present = support > 0;
macroF1 = mean(f1(present));

fprintf('  [%s] accuracy = %.2f %%   macro-F1 = %.3f\n', name, 100 * accuracy, macroF1);

% Save the table
fileID = fopen(fullfile(cfg.tablesDir, ['metrics_' name '.csv']), 'w');
fprintf(fileID, 'Class,Precision,Recall,F1,Support\n');
for c = 1:numClasses
    fprintf(fileID, '%s,%.4f,%.4f,%.4f,%d\n', cfg.classNames{c}, ...
        precision(c), recall(c), f1(c), support(c));
end
fprintf(fileID, 'Overall,%.4f,%.4f,%.4f,%d\n', mean(precision(present)), ...
    mean(recall(present)), macroF1, sum(support));
fclose(fileID);

% Plot and save the confusion matrix
fig = figure('Visible', 'off');
cm = confusionchart(C, cfg.classNames);
cm.Title = sprintf('%s: accuracy = %.2f%%, macro-F1 = %.3f', name, 100 * accuracy, macroF1);
cm.RowSummary = 'row-normalized';
cm.ColumnSummary = 'column-normalized';
saveas(fig, fullfile(cfg.figuresDir, ['confusion_' name '.png']));
close(fig);

metrics.accuracy = accuracy;
metrics.macroF1 = macroF1;
metrics.precision = precision;
metrics.recall = recall;
metrics.f1 = f1;
metrics.confusion = C;

end
