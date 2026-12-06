clear; clc; close all;
% CHECK_MFCC compares our mfcc_extract with the built-in mfcc (Audio Toolbox)
% on the same clip and plots the mel filterbank. Both go in the report.
% Owner: Rujman (Role B)
% Output: results/figures/mel_filterbank.png, results/figures/mfcc_compare.png

cfg = get_config();

%% Choose a clip
% Put the path of any speech clip here (for example one from
% data/raw/musan/speech). If it is empty, a vowel-like test signal is used.
clipPath = '';

if ~isempty(clipPath)
    [x, Fs] = prep_audio(clipPath);
else
    Fs = cfg.Fs;
    e = zeros(cfg.N, 1);
    e(1:round(Fs/150):end) = 1;
    x = filter(1, [1 -2*0.97*cos(2*pi*700/Fs) 0.97^2], e);
    x = x / max(abs(x)) + 0.01 * randn(cfg.N, 1);
end

%% Mel filterbank plot
NFFT = 512;
H = mel_filterbank(Fs, NFFT, 26);
binFreq = (0:NFFT/2) * Fs / NFFT;

figure;
plot(binFreq, H');
grid on; xlabel('Frequency (Hz)'); ylabel('Weight');
title('26-filter mel filterbank (narrow at low f, wide at high f)');
saveas(gcf, fullfile(cfg.figuresDir, 'mel_filterbank.png'));

%% Our MFCC
tic;
Mours = mfcc_extract(x, Fs);
timeOurs = toc;
fprintf('Our MFCC: %d x %d, %.2f s\n', size(Mours, 1), size(Mours, 2), timeOurs);

%% Built-in MFCC (same window and hop)
if exist('mfcc', 'file') == 2
    w = hamming(cfg.winLen, 'periodic');
    tic;
    Mbuilt = mfcc(x, Fs, 'Window', w, 'OverlapLength', cfg.winLen - cfg.hopLen, ...
        'NumCoeffs', cfg.numMFCC, 'LogEnergy', 'Ignore')';
    timeBuilt = toc;
    fprintf('Built-in MFCC: %d x %d, %.2f s\n', size(Mbuilt, 1), size(Mbuilt, 2), timeBuilt);

    % The built-in uses a different filterbank and scaling, so the values
    % are not identical. The correlation over time shows whether each
    % coefficient follows the same shape.
    numCompare = min(size(Mours, 2), size(Mbuilt, 2));
    disp('Coefficient   correlation (ours vs built-in)');
    for n = 1:cfg.numMFCC
        a = Mours(n, 1:numCompare);
        b = Mbuilt(n, 1:numCompare);
        r = sum((a - mean(a)) .* (b - mean(b))) / sqrt(sum((a - mean(a)).^2) * sum((b - mean(b)).^2));
        fprintf('   c%-2d        %.3f\n', n - 1, r);
    end

    figure;
    subplot(2,1,1);
    imagesc(Mours); axis xy; colorbar;
    xlabel('Frame'); ylabel('Coefficient'); title('Our MFCC (mfcc\_extract)');
    subplot(2,1,2);
    imagesc(Mbuilt); axis xy; colorbar;
    xlabel('Frame'); ylabel('Coefficient'); title('Built-in mfcc (Audio Toolbox)');
    saveas(gcf, fullfile(cfg.figuresDir, 'mfcc_compare.png'));
    disp('Saved results/figures/mfcc_compare.png');
else
    disp('Built-in mfcc not found (Audio Toolbox missing), comparison skipped.');
    figure;
    imagesc(Mours); axis xy; colorbar;
    xlabel('Frame'); ylabel('Coefficient'); title('Our MFCC (mfcc\_extract)');
    saveas(gcf, fullfile(cfg.figuresDir, 'mfcc_compare.png'));
end
