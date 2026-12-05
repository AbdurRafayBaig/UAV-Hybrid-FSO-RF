function ok = run_all_tests()
%RUN_ALL_TESTS  Run every test in tests/ and report. Errors if any test fails.
%
%   Each test_*.m is a function that throws an error when a check fails.

root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
setup_paths();
files = dir(fullfile(root, 'tests', 'test_*.m'));
names = sort({files.name});
nfail = 0;
fprintf('\nRunning %d tests\n', numel(names));
for i = 1:numel(names)
    fn = names{i}(1:end-2);
    t0 = tic;
    try
        feval(fn);
        fprintf('  PASS  %-28s (%.1f s)\n', fn, toc(t0));
    catch err
        nfail = nfail + 1;
        fprintf('  FAIL  %-28s %s\n', fn, err.message);
    end
end
ok = nfail == 0;
fprintf('%d passed, %d failed\n\n', numel(names) - nfail, nfail);
if ~ok
    error('run_all_tests:failed', '%d test(s) failed.', nfail);
end
end
