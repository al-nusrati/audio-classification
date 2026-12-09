
function [y, info] = apply_filter(x, filters, filter_type, method)
% APPLY_FILTER
% Applies a designed digital filter to an audio signal.
%
% Inputs:
%   x           : Input audio signal
%   filters     : Structure returned by design_filters()
%   filter_type : 'LPF', 'HPF', or 'BPF'
%   method      : 'Butterworth' or 'FIR'
%
% Outputs:
%   y           : Filtered audio signal
%   info        : Information about the applied filter
%
% Filtering method:
%   filtfilt() is used for zero-phase offline filtering.

    %% 1. Validate input audio

    if isempty(x) || ~isnumeric(x) || ~isreal(x) || ...
            any(~isfinite(x(:)))

        error('Input audio must contain finite real samples.');

    end

    if ~isvector(x)
        error('Input audio must be a mono vector.');
    end

    % Convert audio to a column vector
    x = double(x(:));

    %% 2. Validate filter selection

    filter_type = upper(char(filter_type));

    if ~ismember(filter_type, {'LPF', 'HPF', 'BPF'})
        error('Filter type must be LPF, HPF, or BPF.');
    end

    method = validatestring(method, ...
                            {'Butterworth', 'FIR'});

    %% 3. Retrieve filter coefficients

    if ~isfield(filters, filter_type) || ...
            ~isfield(filters.(filter_type), method)

        error('Selected filter does not exist in the design structure.');

    end

    selected_filter = filters.(filter_type).(method);

    b = selected_filter.b;
    a = selected_filter.a;

    %% 4. Apply zero-phase filtering

    if length(x) <= 3 * (max(length(a), length(b)) - 1)
        error('Audio is too short for filtfilt boundary processing.');
    end

    y = filtfilt(b, a, x);

    %% 5. Store information about filtering

    info.filter_type = filter_type;
    info.method = method;

    info.cutoff_hz = selected_filter.cutoff_hz;
    info.fs = filters.fs;

    info.filter_order = length(b) - 1;

    info.input_samples = length(x);
    info.output_samples = length(y);

    info.filtering_method = 'filtfilt';
    info.phase_distortion = 'Zero-phase filtering';

end