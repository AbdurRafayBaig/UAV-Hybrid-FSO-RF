function set_seed(seed)
%SET_SEED  Seed the random generators in MATLAB and GNU Octave alike.
if exist('OCTAVE_VERSION', 'builtin')
    rand('state', seed);   %#ok<RAND>
    randn('state', seed);  %#ok<RAND>
else
    rng(seed, 'twister');
end
end
