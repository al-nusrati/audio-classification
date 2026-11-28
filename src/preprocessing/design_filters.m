function F = design_filters(fs)
%DESIGN_FILTERS  Design the project's LPF / HPF / BPF.
%   F = design_filters(fs)
%
%   OUTPUT (contract): struct with fields lpf, hpf, bpf; each has .b and .a
%   (numerator / denominator coefficients usable by filter() or filtfilt()).
%
%   OWNER: Role A
%   STATUS: STUB - returns identity filters (b = 1, a = 1), so signals pass unchanged.
%   TODO(Role A):
%     - Choose cutoffs, e.g. HPF ~ 50-80 Hz (remove rumble/DC),
%       LPF ~ 7 kHz (below Nyquist 8 kHz), BPF ~ 300-3400 Hz (telephone speech band).
%     - Design Butterworth IIR (butter) AND an FIR version (fir1) and compare.
%     - Report: freqz magnitude/phase plots, order choice, group delay.
%     - After changing this file run `clear apply_filter` (it caches the design).

    F.lpf = struct('b', 1, 'a', 1);
    F.hpf = struct('b', 1, 'a', 1);
    F.bpf = struct('b', 1, 'a', 1);
    F.fs  = fs;
end
