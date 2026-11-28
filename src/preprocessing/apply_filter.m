function y = apply_filter(x, fs, type)
%APPLY_FILTER  Filter a signal with one of the project's designed filters.
%   y = apply_filter(x, fs, type)      type: 'lpf' | 'hpf' | 'bpf'
%
%   OUTPUT (contract): y has the same size as x.
%
%   OWNER: Role A
%   STATUS: WORKING WRAPPER - real behaviour depends on design_filters.m.
%   TODO(Role A): decide filter() (causal) vs filtfilt() (zero-phase) and justify.

    persistent F
    if isempty(F) || F.fs ~= fs
        F = design_filters(fs);
    end
    if ~isfield(F, type)
        error('apply_filter:badType', 'Unknown filter type "%s".', type);
    end
    y = filter(F.(type).b, F.(type).a, x);
end
