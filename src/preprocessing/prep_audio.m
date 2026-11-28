function [x, fs] = prep_audio(path, startSec)
%PREP_AUDIO  Load an audio file and convert it to the project's standard format.
%   [x, fs] = prep_audio(path)
%   [x, fs] = prep_audio(path, startSec)   % read a 4 s window starting at startSec
%
%   OUTPUT (contract):
%     x  : column vector, length cfg.N (64000), mono, peak-normalised to [-1, 1]
%     fs : 16000
%
%   OWNER: Role A
%   STATUS: WORKING BASELINE (provided so the pipeline runs from Day 1).
%   TODO(Role A):
%     - Justify each step in the report (why mono, why 16 kHz, why 4 s).
%     - Decide: peak vs RMS normalisation; silence trimming before padding?
%     - Plot one example before/after for the report.

    if nargin < 2, startSec = 0; end
    cfg = get_config();

    info = audioinfo(path);
    fsIn = info.SampleRate;
    s0 = max(1, round(startSec * fsIn) + 1);
    s1 = min(info.TotalSamples, s0 + ceil(cfg.duration * fsIn) - 1);
    x = audioread(path, [s0 s1]);

    x = mean(x, 2);                                  % stereo -> mono
    if fsIn ~= cfg.fs
        x = resample(x, cfg.fs, fsIn);               % anti-aliased resampling
    end
    fs = cfg.fs;

    if numel(x) >= cfg.N                             % pad / trim to fixed length
        x = x(1:cfg.N);
    else
        x = [x; zeros(cfg.N - numel(x), 1)];
    end

    pk = max(abs(x));                                % peak normalisation
    if pk > 0, x = x / pk; end
end
