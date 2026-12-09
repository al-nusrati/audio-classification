
function filters = design_filters(fs, makePlots)
% DESIGN_FILTERS
% Designs LPF, HPF and BPF using Butterworth IIR and FIR filters.
%
% Inputs:
%   fs        : Sampling frequency (Hz)
%   makePlots : Generate magnitude and phase response plots (true/false)
%
% Output:
%   filters   : Structure containing filter coefficients and settings
%
% Filter configurations:
%   Butterworth order = 4
%   FIR order         = 100
%   FIR window        = Hamming

    %% 1. Configuration

    if nargin < 1 || isempty(fs)
        fs = 16000;
    end

    if nargin < 2 || isempty(makePlots)
        makePlots = true;
    end

    if ~isscalar(fs) || ~isfinite(fs) || fs <= 0
        error('Sampling frequency must be positive.');
    end

    if fs ~= 16000
        warning('The project uses 16 kHz audio. Check your sampling rate.');
    end

    nyquist = fs / 2;

    % Cutoff frequencies in Hz
    lpf_cutoff = 4000;
    hpf_cutoff = 80;
    bpf_cutoff = [80 4000];

    % Filter orders
    butter_order = 4;
    fir_order = 100;

    %% 2. Validate cutoff frequencies

    if lpf_cutoff >= nyquist || hpf_cutoff <= 0 || ...
            bpf_cutoff(1) <= 0 || bpf_cutoff(2) >= nyquist

        error('Cutoff frequencies must be within the Nyquist range.');

    end

    %% 3. Normalize cutoff frequencies

    lpf_norm = lpf_cutoff / nyquist;
    hpf_norm = hpf_cutoff / nyquist;
    bpf_norm = bpf_cutoff / nyquist;

    %% 4. Design Butterworth filters

    % Low-pass Butterworth
    [b, a] = butter(butter_order, lpf_norm, 'low');

    filters.LPF.Butterworth = struct( ...
        'b', b, 'a', a, ...
        'cutoff_hz', lpf_cutoff);

    % High-pass Butterworth
    [b, a] = butter(butter_order, hpf_norm, 'high');

    filters.HPF.Butterworth = struct( ...
        'b', b, 'a', a, ...
        'cutoff_hz', hpf_cutoff);

    % Band-pass Butterworth
    [b, a] = butter(butter_order, bpf_norm, 'bandpass');

    filters.BPF.Butterworth = struct( ...
        'b', b, 'a', a, ...
        'cutoff_hz', bpf_cutoff);

    %% 5. Design FIR filters using Hamming window

    % Low-pass FIR
    b = fir1(fir_order, lpf_norm, ...
             'low', hamming(fir_order + 1));

    filters.LPF.FIR = struct( ...
        'b', b, 'a', 1, ...
        'cutoff_hz', lpf_cutoff);

    % High-pass FIR
    b = fir1(fir_order, hpf_norm, ...
             'high', hamming(fir_order + 1));

    filters.HPF.FIR = struct( ...
        'b', b, 'a', 1, ...
        'cutoff_hz', hpf_cutoff);

    % Band-pass FIR
    b = fir1(fir_order, bpf_norm, ...
             'bandpass', hamming(fir_order + 1));

    filters.BPF.FIR = struct( ...
        'b', b, 'a', 1, ...
        'cutoff_hz', bpf_cutoff);

    %% 6. Store design information

    filters.fs = fs;
    filters.nyquist = nyquist;

    filters.settings.butter_order = butter_order;
    filters.settings.fir_order = fir_order;
    filters.settings.fir_window = 'Hamming';

    filters.settings.lpf_cutoff = lpf_cutoff;
    filters.settings.hpf_cutoff = hpf_cutoff;
    filters.settings.bpf_cutoff = bpf_cutoff;

    %% 7. Generate frequency response plots

    if makePlots

        filter_names = {'LPF', 'HPF', 'BPF'};

        figure('Name', 'Digital Filter Responses');

        for k = 1:length(filter_names)

            name = filter_names{k};

            % Get Butterworth coefficients
            b_butter = filters.(name).Butterworth.b;
            a_butter = filters.(name).Butterworth.a;

            % Get FIR coefficients
            b_fir = filters.(name).FIR.b;
            a_fir = filters.(name).FIR.a;

            % Calculate frequency responses
            [H_butter, f] = freqz(b_butter, a_butter, 2048, fs);
            [H_fir, ~] = freqz(b_fir, a_fir, 2048, fs);

            % Magnitude response
            subplot(3, 2, 2*k-1);

            plot(f, 20*log10(max(abs(H_butter), 1e-8)), ...
                 'LineWidth', 1.3);

            hold on;

            plot(f, 20*log10(max(abs(H_fir), 1e-8)), ...
                 'LineWidth', 1.3);

            grid on;
            xlim([0 nyquist]);

            title([name ' Magnitude Response']);
            xlabel('Frequency (Hz)');
            ylabel('Magnitude (dB)');

            legend('Butterworth', 'FIR');

            % Phase response
            subplot(3, 2, 2*k);

            phase_butter = unwrap(angle(H_butter)) * 180/pi;
            phase_fir = unwrap(angle(H_fir)) * 180/pi;

            plot(f, phase_butter, 'LineWidth', 1.3);

            hold on;

            plot(f, phase_fir, 'LineWidth', 1.3);

            grid on;
            xlim([0 nyquist]);

            title([name ' Phase Response']);
            xlabel('Frequency (Hz)');
            ylabel('Phase (degrees)');

            legend('Butterworth', 'FIR');

        end

        sgtitle('Butterworth IIR vs FIR Filter Responses');

    end

end