function Fc = fso_cdf(gam, F, Tab, W0_W)
%FSO_CDF  Analytical CDF of the instantaneous FSO SNR of one hop.
%
%   Fc = FSO_CDF(gam, F, Tab, W0_W)
%     gam   SNR values (linear), any shape
%     F     hop struct from fso_link
%     Tab   table from fso_gain_table(F)
%     W0_W  optical transmit power [W]
%
%   Psi = Psi_1mW (W0/1mW)^2 (k_l k_t k_e k_a)^2   (Eq. 8, 31), so
%   P(Psi <= g) = p_aoa + (1 - p_aoa) * G( sqrt(g / Psi_bar) / k_l ),
%   with Psi_bar = Psi_1mW (W0/1 mW)^2 and G from fso_gain_table.
%   Below the table range G is extrapolated as a power law (its exact
%   asymptotic form); above it G = 1.

Psi_bar = F.snr_1mW * (W0_W / 1e-3)^2;
z = sqrt(max(gam, 0) / Psi_bar) / F.kl;
lz = log(z);
if Tab.closed
    if isinf(Tab.xi2)
        logG = -Inf(size(lz));
        logG(lz >= Tab.logA0) = 0;
    else
        logG = min(0, Tab.xi2 * (lz - Tab.logA0));
    end
else
    logG = interp_loglog(Tab, lz);
end
Fc = F.p_aoa + (1 - F.p_aoa) * exp(logG);
Fc(gam <= 0) = F.p_aoa;
Fc = min(max(Fc, 0), 1);
end

function y = interp_loglog(Tab, lz)
x = Tab.logz; g = Tab.logG;
y = zeros(size(lz));
lo = lz < x(1);
hi = lz > x(end);
mid = ~lo & ~hi;
y(mid) = interp1(x, g, lz(mid), 'linear');
% power-law extrapolation from the first finite segment
k = find(isfinite(g), 2);
if numel(k) == 2
    slope = (g(k(2)) - g(k(1))) / (x(k(2)) - x(k(1)));
    y(lo) = g(k(1)) + slope * (lz(lo) - x(k(1)));
else
    y(lo) = -Inf;
end
y(hi) = 0;
y(isnan(lz)) = -Inf;
y = min(y, 0);
end
