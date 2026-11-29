function [x, Fs] = prep_audio(filePath, startSec)
% PREP_AUDIO reads an audio file and converts it to the project format:
% mono, Fs = 16000 Hz, exactly 4 s (64000 samples), peak normalised to 1.
% startSec (optional) is the start time of the 4 s window in seconds.
% Owner: Musab (Role A)
%
% Working baseline, provided so the pipeline runs from day one.
% TODO (Musab): justify each step in the report (why mono, why 16 kHz,
% why 4 s) and plot one clip before and after.

if nargin < 2
    startSec = 0;
end

cfg = get_config();

% Read only the 4 s window that is needed
info = audioinfo(filePath);
Fs_in = info.SampleRate;
startIndex = round(startSec * Fs_in) + 1;
endIndex = min(info.TotalSamples, startIndex + ceil(cfg.duration * Fs_in) - 1);
[x, Fs_in] = audioread(filePath, [startIndex endIndex]);

% Convert stereo audio to mono if necessary
if size(x, 2) > 1
    x = mean(x, 2);
end

% Resample to 16 kHz
if Fs_in ~= cfg.Fs
    x = resample(x, cfg.Fs, Fs_in);
end
Fs = cfg.Fs;

% Pad with zeros or cut so the clip is exactly 4 s long
if length(x) >= cfg.N
    x = x(1:cfg.N);
else
    x = [x; zeros(cfg.N - length(x), 1)];
end

% Normalise so the largest sample is 1
peak = max(abs(x));
if peak > 0
    x = x / peak;
end

end
