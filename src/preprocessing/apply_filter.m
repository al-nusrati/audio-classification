function y = apply_filter(x, Fs, type)
% APPLY_FILTER filters x with one of the filters from design_filters.
% type is 'lpf', 'hpf' or 'bpf'. y has the same size as x.
% Owner: Musab (Role A)
%
% TODO (Musab): decide between filter (causal, as in the echo lab) and
% filtfilt (zero phase) and justify the choice in the report.

F = design_filters(Fs);

if strcmp(type, 'lpf')
    b = F.lpf.b;
    a = F.lpf.a;
elseif strcmp(type, 'hpf')
    b = F.hpf.b;
    a = F.hpf.a;
elseif strcmp(type, 'bpf')
    b = F.bpf.b;
    a = F.bpf.a;
else
    error('Filter type must be lpf, hpf or bpf.');
end

y = filter(b, a, x);

end
