
%% DIGITAL FILTER DESIGN TEST

clc;
clear;
close all;

%% 1. Set project paths

project_root = fileparts(fileparts(mfilename('fullpath')));

addpath(genpath(fullfile(project_root, 'src')));

%% 2. Design filters

fs = 16000;

filters = design_filters(fs, true);

%% 3. Verify filter coefficients

filter_names = {'LPF', 'HPF', 'BPF'};
methods = {'Butterworth', 'FIR'};

for i = 1:length(filter_names)

    for j = 1:length(methods)

        filter = filters.(filter_names{i}).(methods{j});

        assert(~isempty(filter.b));
        assert(~isempty(filter.a));

        assert(all(isfinite(filter.b)));
        assert(all(isfinite(filter.a)));

        fprintf('%s - %s: coefficients verified\n', ...
            filter_names{i}, methods{j});

    end

end

%% 4. Display filter settings

disp('Filter design settings:');
disp(filters.settings);

disp('All filter design tests passed!');

%% 5. Save frequency response figure

figure_file = fullfile(project_root, ...
    'results', 'figures', 'filter_frequency_responses.png');

exportgraphics(gcf, figure_file);

fprintf('Filter response plots saved to:\n%s\n', figure_file);
