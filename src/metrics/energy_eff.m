function ee = energy_eff(cap, cfg, P, pw)
%ENERGY_EFF  Energy efficiency EE = B * C / P_total  [bits/J]   (Eq. 91, 94).
%
%   ee = ENERGY_EFF(cap, cfg, P, pw)
%     cap  ergodic capacity [b/s/Hz] (vector over power points)
%     pw   transmit power per link and per technology [W] (same size)
%
%   P_total = N*M*(W0 + Wm + P_circ) + n_uav * W_hover,
%   W_hover = kappa_h * H_uav^2 (Eq. 81), n_uav = 0 for the direct link,
%   N for a one-hop relay set and N*(M-1) for M >= 2 hops.
%   B (bandwidth), P_circ and kappa_h are ASSUMED values (default_params).

if cfg.M == 1
    n_uav = cfg.N * cfg.via_uav;
else
    n_uav = cfg.N * (cfg.M - 1);
end
W_hover = P.energy.kappa_h * P.geo.H_uav^2;
P_tot = cfg.N * cfg.M * (2 * pw + P.energy.P_circ_W) + n_uav * W_hover;
ee = P.energy.B_Hz * cap ./ P_tot;
end
