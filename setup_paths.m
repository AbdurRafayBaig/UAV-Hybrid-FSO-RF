function root = setup_paths()
%SETUP_PATHS  Add the project's source folders to the path; return the project root.
root = fileparts(mfilename('fullpath'));
sub = {'src/params', 'src/geometry', 'src/fso', 'src/rf', 'src/hybrid', ...
       'src/relay', 'src/metrics', 'src/sim', 'src/opt', 'src/util', 'experiments', 'tests'};
for i = 1:numel(sub)
    addpath(fullfile(root, sub{i}));
end
if ~exist(fullfile(root, 'results'), 'dir')
    mkdir(fullfile(root, 'results'));
end
end
