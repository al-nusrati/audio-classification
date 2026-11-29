function F = design_filters(Fs)
% DESIGN_FILTERS returns the coefficients of the three project filters.
% F.lpf, F.hpf and F.bpf each contain b (numerator) and a (denominator),
% ready to be used with filter(b, a, x) as in the echo cancellation lab.
% Owner: Musab (Role A)
%
% STUB: all three are identity filters (b = 1, a = 1), so the signal
% passes through unchanged.
%
% TODO (Musab): replace the identity filters, for example:
%   Low-pass, 7 kHz cutoff (Nyquist frequency is Fs/2 = 8 kHz):
%       [b, a] = butter(4, 7000/(Fs/2), 'low');
%   High-pass, 80 Hz cutoff (removes DC offset and low rumble):
%       [b, a] = butter(4, 80/(Fs/2), 'high');
%   Band-pass, 300 to 3400 Hz (telephone speech band):
%       [b, a] = butter(4, [300 3400]/(Fs/2), 'bandpass');
%   FIR version for comparison (a = 1):
%       b = fir1(64, 7000/(Fs/2), 'low');
%       a = 1;
%   For the report, plot each response with freqz(b, a, 1024, Fs).

F.lpf.b = 1;
F.lpf.a = 1;

F.hpf.b = 1;
F.hpf.a = 1;

F.bpf.b = 1;
F.bpf.a = 1;

F.Fs = Fs;

end
