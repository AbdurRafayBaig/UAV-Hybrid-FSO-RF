function x = turb_samples(T, n)
%TURB_SAMPLES  n x 1 unit-mean turbulence samples k_t.
%
%   GG: product of two unit-mean Gamma variates, k_t = X*Y with
%       X ~ Gamma(alpha, 1/alpha), Y ~ Gamma(beta, 1/beta)  (Eq. 18).
%   EW: inverse CDF, k_t = eta * (-log(1 - U^(1/a)))^(1/b)    (Eq. 44).

switch T.model
    case 'GG'
        x = rand_gamma(T.alpha, n) / T.alpha .* rand_gamma(T.beta, n) / T.beta;
    case 'EW'
        U = rand(n, 1);
        x = T.eta * (-log1p(-U.^(1 / T.a))).^(1 / T.b);
    otherwise
        error('turb_samples:model', 'Unknown turbulence model "%s".', T.model);
end
end
