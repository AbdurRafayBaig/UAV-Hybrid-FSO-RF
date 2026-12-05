function [E, D] = path_costs(cfg, P, pw)
%PATH_COSTS  Energy E_g (Eq. 81) and delay sum(t) (Eq. 84) of each of the N paths.
%
%   [E, D] = PATH_COSTS(cfg, P, pw)   pw: transmit power per link [W] (scalar)
%     E_g = sum over the hops of (W0 + Wm + W_hover) t
%       W0 = Wm = pw, W_hover = kappa_h H^2 for every hop that starts at a UAV,
%       t = P.relay.slot_s (one transmission slot per hop, ASSUMED)
%     D_g = M t
%   All paths of a configuration share one geometry, so E and D are N x 1
%   constant vectors (the selection rules still use them).

t = P.relay.slot_s;
nu = max(cfg.M - 1, double(cfg.M == 1 && cfg.via_uav));   % UAV transmitters on the path
Wh = P.energy.kappa_h * P.geo.H_uav^2;
Eg = (cfg.M * 2 * pw + nu * Wh) * t;
E = Eg * ones(cfg.N, 1);
D = cfg.M * t * ones(cfg.N, 1);
end
