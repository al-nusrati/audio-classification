clear; clc; close all;
% test_contracts: checks that every function returns the agreed sizes.
% Run it before sending your code to Jawad. Every line must say PASS.
% It checks sizes only, not correctness. Each member should also test their
% own functions, for example pitch detection on a 220 Hz sine wave.

cfg = get_config();
names = {};
results = [];

% Test signal: 2 s stereo 220 Hz tone at 44.1 kHz
% (tests the mono conversion, resampling and zero padding in prep_audio)
Fs_test = 44100;
t = (0:2*Fs_test-1)' / Fs_test;
s = 0.5 * sin(2*pi*220*t) + 0.01 * randn(size(t));
testFile = [tempname, '.wav'];
audiowrite(testFile, [s s], Fs_test);

%% Musab (Role A)
[x, Fs] = prep_audio(testFile);
names{end+1} = 'prep_audio: x is 64000 x 1';
results(end+1) = isequal(size(x), [cfg.N 1]);
names{end+1} = 'prep_audio: Fs = 16000';
results(end+1) = (Fs == cfg.Fs);
names{end+1} = 'prep_audio: max(abs(x)) <= 1';
results(end+1) = (max(abs(x)) <= 1 + 1e-9);

[xc, FsC] = load_audio_clip(testFile, 0.5);
names{end+1} = 'load_audio_clip: 64000 x 1 at 16 kHz';
results(end+1) = isequal(size(xc), [cfg.N 1]) && (FsC == cfg.Fs);

F = design_filters(Fs, false);
filterTypes = {'LPF', 'HPF', 'BPF'};
filterMethods = {'Butterworth', 'FIR'};
allFound = true;
for i = 1:3
    for j = 1:2
        if ~isfield(F, filterTypes{i}) || ~isfield(F.(filterTypes{i}), filterMethods{j})
            allFound = false;
        end
    end
end
names{end+1} = 'design_filters: LPF/HPF/BPF x Butterworth/FIR';
results(end+1) = allFound;

for i = 1:3
    for j = 1:2
        [y, ~] = apply_filter(x, F, filterTypes{i}, filterMethods{j});
        names{end+1} = ['apply_filter(', filterTypes{i}, ', ', filterMethods{j}, '): same size as x'];
        results(end+1) = isequal(size(y), size(x));
    end
end

T = time_features(x, Fs, cfg.winLen / cfg.Fs, cfg.hopLen / cfg.Fs);
names{end+1} = 'time_features: zcr, rms, energy with 398 frames each';
results(end+1) = isstruct(T) && length(T.zcr) == cfg.numFrames && ...
    length(T.rms) == cfg.numFrames && length(T.energy) == cfg.numFrames;
names{end+1} = 'time_features: all values finite';
results(end+1) = all(isfinite([T.zcr; T.rms; T.energy]));

for i = 1:length(cfg.channelModels)
    [y, ~] = add_channel_noise(x, Fs, cfg.channelModels{i}, 10, cfg.nakagamiM);
    names{end+1} = ['add_channel_noise(', cfg.channelModels{i}, '): same size as x'];
    results(end+1) = isequal(size(y), size(x));
end

[y, ~] = add_channel_noise(x, Fs, 'awgn', 10, cfg.nakagamiM);
measuredSNR = 10 * log10(mean(x.^2) / mean((y - x).^2));
names{end+1} = 'add_channel_noise(awgn): SNR within 1 dB of 10 dB';
results(end+1) = (abs(measuredSNR - 10) < 1);

%% Rujman (Role B)
f0a = pitch_autocorr(x, Fs);
names{end+1} = 'pitch_autocorr: 398 x 1';
results(end+1) = isequal(size(f0a), [cfg.numFrames 1]);

f0c = pitch_cepstrum(x, Fs);
names{end+1} = 'pitch_cepstrum: 398 x 1';
results(end+1) = isequal(size(f0c), [cfg.numFrames 1]);

pf = pitch_features(f0a);
names{end+1} = 'pitch_features: 1 x 4';
results(end+1) = isequal(size(pf), [1 4]);

ys = pitch_shift(x, Fs, 2);
names{end+1} = 'pitch_shift: same size as x';
results(end+1) = isequal(size(ys), size(x));

M = mfcc_extract(x, Fs);
names{end+1} = 'mfcc_extract: 13 x 398';
results(end+1) = isequal(size(M), [cfg.numMFCC cfg.numFrames]);

%% Jawad (Role C)
f = extract_features(x, Fs, cfg);
names{end+1} = 'extract_features: 1 x 36';
results(end+1) = isequal(size(f), [1 cfg.featDim]);

xf = apply_prefilter(x, Fs, cfg);
names{end+1} = 'apply_prefilter: same size as x';
results(end+1) = isequal(size(xf), size(x));

silent = corrupt_clip(zeros(cfg.N, 1), Fs, 'rayleigh', 10, cfg);
names{end+1} = 'corrupt_clip: silent clip passes without error';
results(end+1) = isequal(size(silent), [cfg.N 1]);

augSignals = augment(x, Fs, cfg);
allSame = true;
for i = 1:length(augSignals)
    if ~isequal(size(augSignals{i}), size(x))
        allSame = false;
    end
end
names{end+1} = 'augment: every copy same size as x';
results(end+1) = allSame;

delete(testFile);

%% Print results
numFailed = 0;
for i = 1:length(names)
    if results(i)
        fprintf('  PASS  %s\n', names{i});
    else
        fprintf('  FAIL  %s\n', names{i});
        numFailed = numFailed + 1;
    end
end
fprintf('\n%d passed, %d failed\n', length(names) - numFailed, numFailed);
