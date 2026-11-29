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

filterTypes = {'lpf', 'hpf', 'bpf'};
for i = 1:3
    y = apply_filter(x, Fs, filterTypes{i});
    names{end+1} = ['apply_filter(', filterTypes{i}, '): same size as x'];
    results(end+1) = isequal(size(y), size(x));
end

tf = time_features(x, Fs);
names{end+1} = 'time_features: 1 x 6';
results(end+1) = isequal(size(tf), [1 6]);
names{end+1} = 'time_features: all values finite';
results(end+1) = all(isfinite(tf));

for i = 1:length(cfg.channelModels)
    y = add_channel_noise(x, cfg.channelModels{i}, cfg.nakagamiM, 10);
    names{end+1} = ['add_channel_noise(', cfg.channelModels{i}, '): same size as x'];
    results(end+1) = isequal(size(y), size(x));
end

y = add_channel_noise(x, 'awgn', [], 10);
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
