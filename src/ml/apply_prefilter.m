function xf = apply_prefilter(x, Fs, cfg)
% APPLY_PREFILTER filters a clip before feature extraction.
% Uses Musab's design_filters and apply_filter with the filter type in
% cfg.preFilter ('lpf', 'hpf' or 'bpf') and the method in cfg.filterMethod
% ('Butterworth' or 'FIR'). xf has the same size as x.
% Owner: Jawad (Role C)

if nargin < 3
    cfg = get_config();
end

filters = design_filters(Fs, false);           % false = no plots
filterType = upper(cfg.preFilter);             % 'hpf' -> 'HPF'

[xf, ~] = apply_filter(x, filters, filterType, cfg.filterMethod);

end
