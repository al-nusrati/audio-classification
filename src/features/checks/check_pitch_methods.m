clear; clc; close all;
% CHECK_PITCH_METHODS compares autocorrelation and cepstrum pitch detection.
% Test signals have a known pitch, clean and with white noise added at a
% chosen SNR. The table goes in the report (pitch method comparison).
% Owner: Rujman (Role B)
% Output: results/tables/pitch_comparison.csv, results/figures/pitch_tracks.png

cfg = get_config();
Fs = cfg.Fs;
N = cfg.N;
t = (0:N-1)' / Fs;

testF0 = [100 150 220 440];          % Hz
snrList = [Inf 20 10 0];             % dB, Inf = clean
signalTypes = {'sine', 'vowel'};

%% Run every combination
rows = {};
for s = 1:length(signalTypes)
    for i = 1:length(testF0)
        f0True = testF0(i);

        if strcmp(signalTypes{s}, 'sine')
            clean = 0.5 * sin(2*pi*f0True*t);
        else
            % Vowel-like signal: impulse train at f0 through three formant
            % resonators (700, 1200, 2500 Hz), like the source-filter model
            e = zeros(N, 1);
            e(1:round(Fs/f0True):end) = 1;
            clean = e;
            formants = [700 1200 2500];
            for k = 1:length(formants)
                r = 0.97;
                theta = 2*pi*formants(k)/Fs;
                clean = filter(1, [1 -2*r*cos(theta) r^2], clean);
            end
            clean = clean / max(abs(clean));
        end

        for j = 1:length(snrList)
            snr = snrList(j);
            if isinf(snr)
                x = clean;
            else
                noise = randn(N, 1);
                signalPower = sum(clean.^2) / N;
                noisePower = sum(noise.^2) / N;
                noise = noise * sqrt(signalPower / (noisePower * 10^(snr/10)));
                x = clean + noise;
            end

            tic; fA = pitch_autocorr(x, Fs); timeA = toc;
            tic; fC = pitch_cepstrum(x, Fs); timeC = toc;
            pA = pitch_features(fA);
            pC = pitch_features(fC);

            % Error over the frames marked voiced (0 voiced frames -> NaN)
            errA = mean(abs(fA(~isnan(fA)) - f0True));
            errC = mean(abs(fC(~isnan(fC)) - f0True));

            rows(end+1, :) = {signalTypes{s}, f0True, snr, ...
                pA(1), errA, pA(3), timeA, pC(1), errC, pC(3), timeC};

            fprintf('%-5s f0 = %3d Hz, SNR = %4g dB | AC: %6.1f Hz, err %6.1f, voiced %.2f | CEP: %6.1f Hz, err %6.1f, voiced %.2f\n', ...
                signalTypes{s}, f0True, snr, pA(1), errA, pA(3), pC(1), errC, pC(3));
        end
    end
end

%% Save the table
T = cell2table(rows, 'VariableNames', {'Signal', 'TrueF0', 'SNR_dB', ...
    'AC_MeanF0', 'AC_MeanAbsErr', 'AC_VoicedRatio', 'AC_Time_s', ...
    'CEP_MeanF0', 'CEP_MeanAbsErr', 'CEP_VoicedRatio', 'CEP_Time_s'});
writetable(T, fullfile(cfg.tablesDir, 'pitch_comparison.csv'));
disp('Saved results/tables/pitch_comparison.csv');

%% Plot the two pitch tracks for one noisy vowel
e = zeros(N, 1);
e(1:round(Fs/150):end) = 1;
x = filter(1, [1 -2*0.97*cos(2*pi*700/Fs) 0.97^2], e);
x = x / max(abs(x)) + 0.05 * randn(N, 1);
fA = pitch_autocorr(x, Fs);
fC = pitch_cepstrum(x, Fs);
frameTime = ((0:cfg.numFrames-1) * cfg.hopLen + cfg.winLen/2) / Fs;

figure;
subplot(2,1,1);
plot(frameTime, fA, '.');
grid on; xlabel('Time (s)'); ylabel('f0 (Hz)');
title('Autocorrelation pitch track (true f0 = 150 Hz)');
ylim([0 500]);
subplot(2,1,2);
plot(frameTime, fC, '.');
grid on; xlabel('Time (s)'); ylabel('f0 (Hz)');
title('Cepstrum pitch track (true f0 = 150 Hz)');
ylim([0 500]);
saveas(gcf, fullfile(cfg.figuresDir, 'pitch_tracks.png'));
disp('Saved results/figures/pitch_tracks.png');
