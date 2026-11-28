function demo(audioPath, channel, snr)
%DEMO  Live classification of a single clip (for the presentation / viva).
%   demo                         % opens a file picker
%   demo('clip.wav')             % classify a clean clip
%   demo('clip.wav', 'rayleigh', 5)   % corrupt it first, then classify
%
%   Shows waveform, spectrogram, MFCCs and class probabilities.
%   Requires results/models/model_all.mat (produced by run_all).
%
%   OWNER: Role C

    setup_paths();
    cfg = get_config();

    modelFile = fullfile(cfg.paths.models, 'model_all.mat');
    if ~isfile(modelFile)
        error('demo:noModel', 'No trained model. Run run_all first.');
    end
    S = load(modelFile, 'model');
    model = S.model;

    if nargin < 1 || isempty(audioPath)
        [f, p] = uigetfile({'*.wav;*.flac;*.mp3;*.ogg', 'Audio files'});
        if isequal(f, 0), return; end
        audioPath = fullfile(p, f);
    end

    [x, fs] = prep_audio(audioPath);
    titleExtra = 'clean';
    if nargin >= 3
        param = [];
        if strcmpi(channel, 'nakagami'), param = cfg.nakagamiM; end
        x = add_channel_noise(x, channel, param, snr);
        titleExtra = sprintf('%s, SNR %g dB', channel, snr);
    end

    feat = extract_features(x, fs, cfg);
    [label, scores] = predict_model(model, feat);

    t = (0:numel(x)-1) / fs;
    M = mfcc_extract(apply_filter(x, fs, cfg.preFilter), fs);

    figure('Name', 'Audio Classification Demo', 'Color', 'w', 'Position', [100 100 1100 700]);
    tl = tiledlayout(2, 2, 'TileSpacing', 'compact');
    title(tl, sprintf('Prediction: %s   (%s)', string(label), titleExtra), ...
        'FontSize', 16, 'FontWeight', 'bold');

    nexttile; plot(t, x); xlabel('Time (s)'); ylabel('Amplitude');
    title('Waveform'); xlim([0 t(end)]);

    nexttile; spectrogram(x, hamming(cfg.winLen), cfg.winLen - cfg.hopLen, 512, fs, 'yaxis');
    title('Spectrogram');

    nexttile; imagesc(M); axis xy; colorbar;
    xlabel('Frame'); ylabel('MFCC index'); title('MFCCs');

    nexttile; bar(categorical(model.classes, model.classes), scores);
    ylim([0 1]); ylabel('Probability'); title('Class scores');

    fprintf('File: %s\nPrediction: %s\n', audioPath, string(label));
    for k = 1:numel(model.classes)
        fprintf('  %-7s %.3f\n', model.classes{k}, scores(k));
    end

    sound(x, fs);
end
