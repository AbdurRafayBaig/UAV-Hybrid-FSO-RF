function [f, logPout, ee] = opt_eval(S, P, x, k, slipt)
%OPT_EVAL  Objective of the Phase C problem at x = [H (m), p (dBm)] for relay mode k.
%
%   [f, logPout, ee] = OPT_EVAL(S, P, x, k, slipt)
%     x      n x 2 points (rows), clipped to the bounds
%     k      index into S.modes
%     slipt  true: harvested SLIPT power is credited to the energy (Eq. 115)
%   Utility to MAXIMISE (Eq. 103, 116):
%     f = lambda1 * min(-log10 Pout, T)/T + lambda2 * EE/EE_max
%   with EE = B C / (P_tot - slipt * P_harvested) (Eq. 94), T = P.opt.rel_target
%   (reliability counts up to an outage of 10^-T, ASSUMED) and EE_max the
%   largest EE on the surface grid, so both terms lie in [0, 1].
%   Bilinear interpolation of the opt_surface tables (non-uniform grids).

gH = S.H(:); gp = S.p(:);
nH = numel(gH); np = numel(gp);
H = min(max(x(:, 1), gH(1)), gH(end));
p = min(max(x(:, 2), gp(1)), gp(end));
n = numel(H);
i = min(max(sum(repmat(H, 1, nH) >= repmat(gH.', n, 1), 2), 1), nH - 1);
j = min(max(sum(repmat(p, 1, np) >= repmat(gp.', n, 1), 2), 1), np - 1);
a = (H - gH(i)) ./ (gH(i + 1) - gH(i));
b = (p - gp(j)) ./ (gp(j + 1) - gp(j));
i00 = i + (j - 1) * nH;                    % linear indices of the cell corners
w00 = (1 - a) .* (1 - b); w10 = a .* (1 - b); w01 = (1 - a) .* b; w11 = a .* b;
T = S.logPout2{k};
logPout = w00 .* T(i00) + w10 .* T(i00 + 1) + w01 .* T(i00 + nH) + w11 .* T(i00 + nH + 1);
T = S.cap;
cap = w00 .* T(i00) + w10 .* T(i00 + 1) + w01 .* T(i00 + nH) + w11 .* T(i00 + nH + 1);
T = S.Ptot;
if slipt
    T = T - S.Ph;
end
Pt = w00 .* T(i00) + w10 .* T(i00 + 1) + w01 .* T(i00 + nH) + w11 .* T(i00 + nH + 1);
ee = P.energy.B_Hz * cap ./ Pt;
f = P.opt.lambda1 * min(-logPout, P.opt.rel_target) / P.opt.rel_target ...
    + P.opt.lambda2 * ee / S.EE_max;
end
