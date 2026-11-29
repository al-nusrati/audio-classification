function setup_paths()
% SETUP_PATHS adds the project folders to the MATLAB path.
% Run it once every time MATLAB is opened.

rootDir = fileparts(fileparts(mfilename('fullpath')));

addpath(genpath(fullfile(rootDir, 'src')));
addpath(fullfile(rootDir, 'scripts'));
addpath(fullfile(rootDir, 'tests'));

disp(['Paths set. Project root: ', rootDir]);

end
