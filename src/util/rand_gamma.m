function x = rand_gamma(a, n)
%RAND_GAMMA  n x 1 Gamma(a, 1) random numbers (shape a > 0, scale 1).
%
%   Marsaglia & Tsang (2000) squeeze method, vectorised. It needs only
%   rand/randn, so the project runs without the Statistics Toolbox and
%   identically in MATLAB and GNU Octave. For a < 1 the boost
%   Gamma(a) = Gamma(a+1) * U^(1/a) is used.

if a <= 0
    error('rand_gamma:shape', 'Shape must be positive.');
end
boost = a < 1;
ae = a + boost;                 % effective shape >= 1
d = ae - 1/3;
c = 1 / sqrt(9 * d);
x = zeros(n, 1);
todo = (1:n).';
while ~isempty(todo)
    m = numel(todo);
    z = randn(m, 1);
    v = (1 + c * z).^3;
    u = rand(m, 1);
    ok = v > 0;
    acc = false(m, 1);
    lv = zeros(m, 1);
    lv(ok) = log(v(ok));
    acc(ok) = log(u(ok)) < 0.5 * z(ok).^2 + d - d * v(ok) + d * lv(ok);
    x(todo(acc)) = d * v(acc);
    todo = todo(~acc);
end
if boost
    x = x .* rand(n, 1).^(1 / a);
end
end
