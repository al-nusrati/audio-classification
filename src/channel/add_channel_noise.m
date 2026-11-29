function y = add_channel_noise(x, model, param, snr)
% ADD_CHANNEL_NOISE passes a signal through a fading channel and adds AWGN.
%   y = h * x + n
%   model = 'awgn'     : h = 1
%   model = 'rayleigh' : h is Rayleigh distributed with mean(h^2) = 1
%   model = 'nakagami' : h is Nakagami-m distributed with Omega = 1, param = m
%   n is white Gaussian noise with power Pn = Ps / 10^(snr/10)
% y has the same size as x.
% Owner: Musab (Role A)
%
% AWGN works. Rayleigh and Nakagami are STUBS and still use h = 1.
%
% TODO (Musab): replace h = 1 for the two fading models, for example
% with one value of h for the whole clip (block fading):
%   Rayleigh:  h = sqrt(randn^2 + randn^2) / sqrt(2);
%   Nakagami:  h = sqrt(gamrnd(param, 1/param));
% Decide between block fading (one h per clip) and fast fading (one h per
% sample) and justify it in the report. Plot the PDF of both models.

% Signal power and the noise power needed for the requested SNR
Ps = mean(x.^2);
Pn = Ps / 10^(snr / 10);
n = sqrt(Pn) * randn(size(x));

if strcmp(model, 'awgn')
    h = 1;
elseif strcmp(model, 'rayleigh')
    h = 1;          % STUB
elseif strcmp(model, 'nakagami')
    h = 1;          % STUB
else
    error('Channel model must be awgn, rayleigh or nakagami.');
end

y = h .* x + n;

end
