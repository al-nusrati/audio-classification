function sigs = augment(x, fs, cfg)
%AUGMENT  Create augmented copies of a clip (TRAIN SPLIT ONLY).
%   sigs = augment(x, fs, cfg)
%
%   OUTPUT: 1 x K cell array of signals, same length as x. Does NOT include x.
%     - pitch shift by each value in cfg.augment.semitones   (uses Role B's pitch_shift)
%     - AWGN at cfg.augment.snr dB                           (uses Role A's add_channel_noise)
%     - random circular time shift up to cfg.augment.maxShift s
%
%   OWNER: Role C

    if nargin < 3, cfg = get_config(); end
    sigs = {};

    for st = cfg.augment.semitones
        sigs{end+1} = pitch_shift(x, fs, st); %#ok<AGROW>
    end

    sigs{end+1} = add_channel_noise(x, 'awgn', [], cfg.augment.snr);

    maxS = round(cfg.augment.maxShift * fs);
    sigs{end+1} = circshift(x, randi([-maxS, maxS]));

    for k = 1:numel(sigs)                       % keep amplitude range consistent
        pk = max(abs(sigs{k}));
        if pk > 0, sigs{k} = sigs{k} / pk; end
    end
end
