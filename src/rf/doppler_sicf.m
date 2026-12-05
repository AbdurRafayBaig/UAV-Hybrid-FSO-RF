function S = doppler_sicf(sigma_eps)
%DOPPLER_SICF  Mean useful-signal factor E[sinc^2(eps)], eps ~ N(0, sigma_eps^2).
%
%   Eq. 70 uses sinc^2 of the normalised carrier-frequency offset and its
%   second-order Taylor form 1 - pi^2 eps^2 / 3. Here the expectation over
%   the Gaussian velocity is evaluated exactly by quadrature, so it is also
%   valid when sigma_eps is not small. S = 1 for sigma_eps = 0.

if sigma_eps <= 0
    S = 1;
    return
end
z = linspace(-8, 8, 1601);
phi = exp(-z.^2 / 2) / sqrt(2 * pi);
e = sigma_eps * z;
sc = ones(size(e));
nz = e ~= 0;
sc(nz) = (sin(pi * e(nz)) ./ (pi * e(nz))).^2;
S = trapz(z, sc .* phi);
end
