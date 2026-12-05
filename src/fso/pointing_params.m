function PE = pointing_params(D_rx, w_z, sigma_s)
%POINTING_PARAMS  Pointing-error parameters (Eq. 21-27).
%
%   PE = POINTING_PARAMS(D_rx, w_z, sigma_s)
%     D_rx    receiver aperture diameter [m] (radius a = D_rx/2)
%     w_z     beam radius at the receiver [m]
%     sigma_s jitter std of the radial displacement (Rayleigh, Eq. 21) [m]
%
%   v       = sqrt(pi) a / (sqrt(2) w_z)
%   A0      = erf(v)^2                            (fraction collected, r = 0)
%   w_zeq^2 = w_z^2 sqrt(pi) erf(v) / (2 v exp(-v^2))
%   xi      = w_zeq / (2 sigma_s)                 (Eq. 25-27)
%   k_e     = A0 exp(-2 r^2 / w_zeq^2),  F_ke(x) = (x/A0)^(xi^2), 0 <= x <= A0.

a = D_rx / 2;
v = sqrt(pi) * a / (sqrt(2) * w_z);
PE.A0 = erf(v)^2;
PE.wzeq = sqrt(w_z^2 * sqrt(pi) * erf(v) / (2 * v * exp(-v^2)));
PE.sigma_s = sigma_s;
if sigma_s > 0
    PE.xi = PE.wzeq / (2 * sigma_s);
else
    PE.xi = Inf;                         % no pointing error: k_e = A0
end
end
