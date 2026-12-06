function H = mel_filterbank(Fs, NFFT, numFilters)
% MEL_FILTERBANK builds a bank of triangular filters spaced on the mel scale.
% Output H is numFilters x (NFFT/2 + 1). Row m is the m-th triangle,
% sampled at the FFT bin frequencies 0, Fs/NFFT, 2*Fs/NFFT, ..., Fs/2.
% Owner: Rujman (Role B)
%
% The ear hears pitch on a roughly logarithmic scale, so the filters are
% narrow at low frequencies and wide at high frequencies.
%   mel = 2595 * log10(1 + f / 700)
%   f   = 700 * (10^(mel / 2595) - 1)

numBins = NFFT / 2 + 1;
binFreq = (0:numBins-1) * Fs / NFFT;          % frequency of each FFT bin (Hz)

% numFilters + 2 points equally spaced in mel, from 0 Hz to Fs/2
melLow = 2595 * log10(1 + 0 / 700);
melHigh = 2595 * log10(1 + (Fs / 2) / 700);
melPoints = linspace(melLow, melHigh, numFilters + 2);
hzPoints = 700 * (10 .^ (melPoints / 2595) - 1);

H = zeros(numFilters, numBins);

for m = 1:numFilters
    fLeft = hzPoints(m);
    fCenter = hzPoints(m + 1);
    fRight = hzPoints(m + 2);

    for b = 1:numBins
        f = binFreq(b);
        if f >= fLeft && f <= fCenter
            H(m, b) = (f - fLeft) / (fCenter - fLeft);       % rising edge
        elseif f > fCenter && f <= fRight
            H(m, b) = (fRight - f) / (fRight - fCenter);     % falling edge
        end
    end
end

end
