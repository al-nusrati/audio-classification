function f = extract_features(x, fs, cfg)
%EXTRACT_FEATURES  Full feature vector for one clip (glues Role A + Role B code).
%   f = extract_features(x, fs, cfg)
%
%   OUTPUT: 1 x cfg.featDim (36) row vector, layout fixed by cfg.featGroups:
%     1-26  : MFCC mean (13) + MFCC std (13)          <- mfcc_extract   (Role B)
%     27-32 : ZCR / RMS / energy  mean + std          <- time_features  (Role A)
%     33-36 : f0 mean, f0 std, voiced ratio, f0 range <- pitch_*        (Role B)
%
%   OWNER: Role C

    if nargin < 3, cfg = get_config(); end

    xf = apply_filter(x, fs, cfg.preFilter);

    M  = mfcc_extract(xf, fs);
    mf = [mean(M, 2).', std(M, 0, 2).'];

    tf = time_features(xf, fs);

    switch cfg.pitchMethod
        case 'autocorr', f0 = pitch_autocorr(xf, fs);
        case 'cepstrum', f0 = pitch_cepstrum(xf, fs);
        otherwise, error('extract_features:pitch', 'Unknown pitch method.');
    end
    pf = pitch_features(f0);

    f = [mf, tf, pf];
    if numel(f) ~= cfg.featDim
        error('extract_features:dim', ...
            'Feature length %d ~= cfg.featDim %d - someone broke a contract.', ...
            numel(f), cfg.featDim);
    end
    f(~isfinite(f)) = 0;
end
