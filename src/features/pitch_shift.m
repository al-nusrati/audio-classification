function y = pitch_shift(x, Fs, semitones)
% PITCH_SHIFT changes the pitch of a signal without changing its length.
% semitones = +2 raises the pitch by two semitones, -2 lowers it.
% y has the same size as x. Used by augment.m for data augmentation.
% Owner: Rujman (Role B)
%
% Lab 7 Part D: playing audio at 1.5*Fs makes it higher AND shorter.
% Resampling alone does the same thing. To change only the pitch:
%   Step 1. Stretch the signal in time by "ratio" without changing its
%           pitch, using WSOLA (Waveform Similarity Overlap-Add).
%   Step 2. Resample the stretched signal by 1/ratio. This brings the
%           length back to the original and multiplies the pitch by ratio.
%   Step 3. Pad or trim to exactly length(x).
% ratio = 2^(semitones/12), because 12 semitones (one octave) double f0.
%
% Why WSOLA and not plain overlap-add: plain OLA reads frames every Ha
% samples and writes them every Hs samples without lining up their phase.
% The overlapping frames then interfere and the pitch itself moves, which
% undoes the shift. WSOLA moves each read position by up to +-tol samples
% to the place where the new frame best matches (highest cross-correlation)
% the natural continuation of the previous frame, so the waveform joins
% smoothly and the pitch is kept.

if semitones == 0
    y = x;
    return;
end

x = x(:);
N = length(x);
ratio = 2 ^ (semitones / 12);

%% Step 1: time stretch by ratio with WSOLA
L = 1024;                              % frame length (64 ms at 16 kHz)
Hs = L / 2;                            % synthesis hop (50% overlap)
Ha = Hs / ratio;                       % analysis hop
tol = 128;                             % search range for the best match (samples)
w = hanning(L, 'periodic');

targetLen = round(N * ratio);          % length after stretching
numFrames = ceil(targetLen / Hs) + 1;

% Zero padding so every frame and every search position is inside the signal
xp = [zeros(tol, 1); x; zeros(2*L + 2*tol, 1)];

stretched = zeros((numFrames - 1) * Hs + L, 1);
windowSum = zeros((numFrames - 1) * Hs + L, 1);

prevPos = tol + 1;                     % first frame starts at x(1)
for k = 0:numFrames-1
    nominalPos = tol + 1 + round(k * Ha);

    if k == 0
        bestPos = prevPos;
    else
        % Natural continuation of the previous frame
        natural = xp(prevPos + Hs : prevPos + Hs + L - 1);

        % Search nominalPos-tol ... nominalPos+tol for the best match
        bestPos = nominalPos;
        bestCorr = -Inf;
        for d = -tol:tol
            pos = nominalPos + d;
            if pos < 1 || pos + L - 1 > length(xp)
                continue;
            end
            corrValue = sum(natural .* xp(pos:pos + L - 1));
            if corrValue > bestCorr
                bestCorr = corrValue;
                bestPos = pos;
            end
        end
    end

    if bestPos + L - 1 > length(xp)
        break;
    end

    outStart = k * Hs + 1;
    frame = xp(bestPos:bestPos + L - 1) .* w;
    stretched(outStart:outStart + L - 1) = stretched(outStart:outStart + L - 1) + frame;
    windowSum(outStart:outStart + L - 1) = windowSum(outStart:outStart + L - 1) + w;

    prevPos = bestPos;
end

% Divide by the summed windows so the amplitude stays the same
windowSum(windowSum < 1e-6) = 1;
stretched = stretched ./ windowSum;
stretched = stretched(1:min(targetLen, length(stretched)));

%% Step 2: resample by 1/ratio (length back to about N, pitch times ratio)
[p, q] = rat(1 / ratio, 1e-3);
shifted = resample(stretched, p, q);

%% Step 3: same length as the input
if length(shifted) >= N
    y = shifted(1:N);
else
    y = [shifted; zeros(N - length(shifted), 1)];
end

% Keep the same peak level as the input
if max(abs(y)) > 0
    y = y * (max(abs(x)) / max(abs(y)));
end

end
