function metrics = evaluate_model(model, X, y, tag, cfg)
%EVALUATE_MODEL  Accuracy, confusion matrix and per-class precision/recall/F1.
%   metrics = evaluate_model(model, X, y, tag, cfg)
%
%   Saves:
%     results/tables/metrics_<tag>.csv
%     results/figures/confusion_<tag>.png
%
%   OWNER: Role C

    if nargin < 5, cfg = get_config(); end

    yhat = predict_model(model, X);
    classes = categorical(cfg.classNames, cfg.classNames);
    C = confusionmat(y, yhat, 'Order', classes);    % rows = true, cols = predicted

    tp = diag(C);
    precision = tp ./ max(sum(C, 1).', 1);
    recall    = tp ./ max(sum(C, 2),   1);
    f1        = 2 * precision .* recall ./ max(precision + recall, eps);
    support   = sum(C, 2);

    acc     = sum(tp) / sum(C(:));
    macroF1 = mean(f1);

    Class = string(cfg.classNames).';
    tbl = table(Class, precision, recall, f1, support);
    tbl = [tbl; table("macro/overall", mean(precision), mean(recall), macroF1, sum(support), ...
        'VariableNames', tbl.Properties.VariableNames)];
    writetable(tbl, fullfile(cfg.paths.tables, "metrics_" + tag + ".csv"));

    fig = figure('Visible', 'off');
    cc = confusionchart(C, cfg.classNames);
    cc.Title = sprintf('%s  |  acc = %.2f%%  |  macro-F1 = %.3f', tag, 100*acc, macroF1);
    cc.RowSummary = 'row-normalized';
    cc.ColumnSummary = 'column-normalized';
    exportgraphics(fig, fullfile(cfg.paths.figures, "confusion_" + tag + ".png"), 'Resolution', 200);
    close(fig);

    fprintf('  [%s] accuracy = %.2f %%   macro-F1 = %.3f\n', tag, 100*acc, macroF1);

    metrics.accuracy  = acc;
    metrics.macroF1   = macroF1;
    metrics.confusion = C;
    metrics.table     = tbl;
end
