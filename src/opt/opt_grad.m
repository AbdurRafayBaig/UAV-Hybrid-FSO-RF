function g = opt_grad(fun, u)
%OPT_GRAD  Central finite-difference gradient of fun at the rows of u (normalised box [0,1]^2).
%   All 4 n shifted points are evaluated in one vectorised call of fun.
h = 1e-3;
n = size(u, 1);
up1 = u; up1(:, 1) = min(u(:, 1) + h, 1);
um1 = u; um1(:, 1) = max(u(:, 1) - h, 0);
up2 = u; up2(:, 2) = min(u(:, 2) + h, 1);
um2 = u; um2(:, 2) = max(u(:, 2) - h, 0);
f = fun([up1; um1; up2; um2]);
g = [(f(1:n) - f(n+1:2*n)) ./ (up1(:, 1) - um1(:, 1)), ...
     (f(2*n+1:3*n) - f(3*n+1:4*n)) ./ (up2(:, 2) - um2(:, 2))];
end
