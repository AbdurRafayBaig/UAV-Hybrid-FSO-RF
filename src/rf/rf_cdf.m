function Fc = rf_cdf(gam, R, Wm_W)
%RF_CDF  Analytical CDF of the instantaneous RF SNR (Eq. 63/66), with Doppler.
%
%   Fc = RF_CDF(gam, R, Wm_W)
%     gam  SNR values (linear), R from rf_link, Wm_W RF transmit power [W].
%
%   Without Doppler: F(g) = gammainc(m g / Psi_bar, m)  (regularised lower
%   incomplete gamma, i.e. gamma_inc(m, m g/Psi_bar)/Gamma(m), Eq. 63).
%   With Doppler (S < 1) Psi_eff = Psi S/(1 + Psi(1-S)) is increasing in Psi
%   and bounded by S/(1-S), so F_eff(g) = F(g/(S - g(1-S))) for
%   g < S/(1-S) and F_eff(g) = 1 above.

Psi_bar = R.snr_per_W * Wm_W;
m = R.m;
g = max(gam, 0);
S = R.S;
if S < 1
    cap = S / (1 - S);
    den = S - g * (1 - S);
    x = inf(size(g));
    ok = g < cap;
    x(ok) = g(ok) ./ den(ok);
else
    x = g;
end
Fc = ones(size(g));
fin = isfinite(x);
Fc(fin) = gammainc(m * x(fin) / Psi_bar, m);
end
