function y = add_channel_noise(x, model, param, snr)
%ADD_CHANNEL_NOISE  Pass a signal through a fading channel and add AWGN.
%   y = add_channel_noise(x, model, param, snr)
%
%   Model:  y = h .* x + n
%     model = 'awgn'     : h = 1
%     model = 'rayleigh' : h ~ Rayleigh, scaled so E[h^2] = 1     (param unused, pass [])
%     model = 'nakagami' : h ~ Nakagami-m, Omega = E[h^2] = 1     (param = m, m >= 0.5)
%     n ~ N(0, Pn), Pn = Ps / 10^(snr/10), Ps = mean(x.^2)
%
%   OUTPUT (contract): y has the same size as x.
%
%   OWNER: Role A
%   STATUS: PARTIAL - AWGN works; fading models currently use h = 1 (warning shown).
%   TODO(Role A):
%     - Rayleigh: h = sqrt(X1^2 + X2^2) with X1, X2 ~ N(0, 1/2)  (or raylrnd(1/sqrt(2)))
%     - Nakagami: h = sqrt(G), G ~ Gamma(shape = m, scale = Omega/m)  (gamrnd)
%     - Decide block fading (one h per clip / per frame) vs fast fading (h per sample)
%       and justify it in the report.
%     - Report: PDFs of both models + their equations.

    Ps = mean(x.^2);
    Pn = Ps / 10^(snr / 10);
    n  = sqrt(Pn) * randn(size(x));

    switch lower(model)
        case 'awgn'
            h = 1;
        case {'rayleigh', 'nakagami'}
            warning('add_channel_noise:stub', ...
                '%s fading not implemented yet (Role A) - using h = 1.', model);
            h = 1;
        otherwise
            error('add_channel_noise:badModel', 'Unknown model "%s".', model);
    end

    y = h .* x + n;
end
