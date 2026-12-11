function f = extract_features(x, Fs, cfg)
% EXTRACT_FEATURES builds the 1 x 36 feature vector of one clip.
%   Columns 1 to 26  : MFCC mean (13) and std (13)        mfcc_extract   (Rujman)
%   Columns 27 to 32 : ZCR, RMS and energy, mean and std  time_features  (Musab)
%   Columns 33 to 36 : f0 mean, f0 std, voiced ratio, f0 range  pitch    (Rujman)
% Owner: Jawad (Role C)

if nargin < 3
    cfg = get_config();
end

% Filter the clip before extracting features
% Design the required filter and apply it
filters = design_filters(Fs, false);

switch lower(cfg.preFilter)
    case 'lpf'
        filter_type = 'LPF';
    case 'hpf'
        filter_type = 'HPF';
    case 'bpf'
        filter_type = 'BPF';
    otherwise
        error('Unknown preFilter setting: %s', cfg.preFilter);
end

[xf, ~] = apply_filter(x, filters, filter_type, 'Butterworth');

% MFCC: mean and standard deviation of each coefficient over all frames
M = mfcc_extract(xf, Fs);
mfccMean = mean(M, 2)';
mfccStd = std(M, 0, 2)';

% Time-domain features
tf = time_features(xf, Fs);

% Pitch features
if strcmp(cfg.pitchMethod, 'cepstrum')
    f0 = pitch_cepstrum(xf, Fs);
else
    f0 = pitch_autocorr(xf, Fs);
end
pf = pitch_features(f0);

f = [mfccMean, mfccStd, tf(:)', pf(:)'];

if length(f) ~= cfg.featDim
    error('Feature vector has %d values instead of %d.', length(f), cfg.featDim);
end

% Replace NaN or Inf values with 0
f(~isfinite(f)) = 0;

end
