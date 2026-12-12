function y = corrupt_clip(x, Fs, channel, snr, cfg)
% CORRUPT_CLIP passes a clip through a channel using Musab's
% add_channel_noise: channel is 'awgn', 'rayleigh' or 'nakagami'.
% A silent clip has zero power, so no SNR can be set for it. It is
% returned unchanged instead of stopping the whole run.
% Owner: Jawad (Role C)

if nargin < 5
    cfg = get_config();
end

if max(abs(x)) == 0
    y = x;
else
    [y, ~] = add_channel_noise(x, Fs, channel, snr, cfg.nakagamiM);
end

end
