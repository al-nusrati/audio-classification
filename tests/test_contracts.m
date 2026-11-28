function test_contracts()
%TEST_CONTRACTS  Check that every module returns the agreed shapes.
%   >> setup_paths; test_contracts
%
%   Run this BEFORE opening a pull request. If it fails, the PR is not merged.
%   It checks interfaces (sizes / types), not correctness - each role should add
%   its own correctness tests (e.g. pitch on a known 220 Hz tone).

    cfg = get_config();
    nPass = 0; nFail = 0;

    % synthetic stereo 44.1 kHz clip, 2 s -> exercises mono, resample and padding
    fsIn = 44100;
    t = (0:2*fsIn-1).' / fsIn;
    s = 0.5 * sin(2*pi*220*t) + 0.01 * randn(size(t));
    wav = [tempname, '.wav'];
    audiowrite(wav, [s s], fsIn);
    c = onCleanup(@() delete(wav));

    % ---------------- Role A ----------------
    [x, fs] = prep_audio(wav);
    check('prep_audio: x is N x 1',      isequal(size(x), [cfg.N 1]));
    check('prep_audio: fs = 16000',      fs == cfg.fs);
    check('prep_audio: |x| <= 1',        max(abs(x)) <= 1 + 1e-9);

    for ty = {'lpf', 'hpf', 'bpf'}
        y = apply_filter(x, fs, ty{1});
        check(['apply_filter(' ty{1} '): same size'], isequal(size(y), size(x)));
    end

    tf = time_features(x, fs);
    check('time_features: 1 x 6',        isequal(size(tf), [1 6]));
    check('time_features: finite',       all(isfinite(tf)));

    ws = warning('off', 'add_channel_noise:stub');
    for m = {'awgn', 'rayleigh', 'nakagami'}
        y = add_channel_noise(x, m{1}, cfg.nakagamiM, 10);
        check(['add_channel_noise(' m{1} '): same size'], isequal(size(y), size(x)));
    end
    warning(ws);
    y = add_channel_noise(x, 'awgn', [], 10);
    measured = 10*log10(mean(x.^2) / mean((y - x).^2));
    check('add_channel_noise(awgn): SNR within 1 dB', abs(measured - 10) < 1);

    % ---------------- Role B ----------------
    f0a = pitch_autocorr(x, fs);
    f0c = pitch_cepstrum(x, fs);
    check('pitch_autocorr: numFrames x 1', isequal(size(f0a), [cfg.numFrames 1]));
    check('pitch_cepstrum: numFrames x 1', isequal(size(f0c), [cfg.numFrames 1]));

    pf = pitch_features(f0a);
    check('pitch_features: 1 x 4',       isequal(size(pf), [1 4]));

    ys = pitch_shift(x, fs, 2);
    check('pitch_shift: same size',      isequal(size(ys), size(x)));

    M = mfcc_extract(x, fs);
    check('mfcc_extract: 13 x numFrames', isequal(size(M), [cfg.numMFCC cfg.numFrames]));

    % ---------------- Role C ----------------
    f = extract_features(x, fs, cfg);
    check('extract_features: 1 x featDim', isequal(size(f), [1 cfg.featDim]));

    a = augment(x, fs, cfg);
    check('augment: all same size',      all(cellfun(@(z) isequal(size(z), size(x)), a)));

    fprintf('\n%d passed, %d failed\n', nPass, nFail);
    if nFail > 0
        error('test_contracts:failed', '%d contract check(s) failed.', nFail);
    end

    function check(name, ok)
        if ok
            nPass = nPass + 1; fprintf('  PASS  %s\n', name);
        else
            nFail = nFail + 1; fprintf('  FAIL  %s\n', name);
        end
    end
end
