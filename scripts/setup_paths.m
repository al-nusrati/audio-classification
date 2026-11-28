function setup_paths()
%SETUP_PATHS  Add every project folder to the MATLAB path. Run once per session.
    root = fileparts(fileparts(mfilename('fullpath')));
    addpath(genpath(fullfile(root, 'src')));
    addpath(fullfile(root, 'scripts'));
    addpath(fullfile(root, 'tests'));
    fprintf('Paths set. Project root: %s\n', root);
end
