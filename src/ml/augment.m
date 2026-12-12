function augSignals = augment(x, Fs, cfg)
% AUGMENT makes extra copies of a training clip:
%   pitch shifted up and down (pitch_shift, Rujman)
%   with white noise at cfg.augSNR dB (add_channel_noise, Musab)
%   circularly shifted in time by a random delay
% Used for the training set only. The original clip is not included.
% Owner: Jawad (Role C)

if nargin < 3
    cfg = get_config();
end

augSignals = {};

% Pitch shifted copies
for i = 1:length(cfg.augSemitones)
    augSignals{end+1} = pitch_shift(x, Fs, cfg.augSemitones(i));
end

% Noisy copy
augSignals{end+1} = corrupt_clip(x, Fs, 'awgn', cfg.augSNR, cfg);

% Time shifted copy, random delay D in samples
maxShift = round(cfg.augMaxShift * Fs);
D = randi([-maxShift, maxShift]);
augSignals{end+1} = circshift(x, D);

% Normalise every copy so the largest sample is 1, same as prep_audio
for i = 1:length(augSignals)
    peak = max(abs(augSignals{i}));
    if peak > 0
        augSignals{i} = augSignals{i} / peak;
    end
end

end
