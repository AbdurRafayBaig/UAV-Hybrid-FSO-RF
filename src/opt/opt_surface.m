function S = opt_surface(cfg, W, P)
%OPT_SURFACE  Response surface of the Phase C optimisation problem on an (H, p) grid.
%
%   S = OPT_SURFACE(cfg, W, P) evaluates, for every UAV altitude H in
%   P.opt.H_grid and transmit power p in P.opt.p_grid [dBm]:
%     S.logPout(k, iH, ip)  log10 outage of relay mode k (S.modes, Sec. 3.5.2),
%                           all at the nominal threshold psi_th
%     S.cap(iH, ip)         ergodic capacity of the max-min relay set [b/s/Hz]
%     S.Ptot(iH, ip)        total power without SLIPT [W] (energy_eff)
%     S.Ph(iH, ip)          total SLIPT power harvested by the UAV receivers [W]
%   All values are analytical (Eq. 68, 90, 93, 94). The optimisers then work
%   on a bilinear interpolation of these tables, so one objective evaluation
%   costs microseconds instead of a full channel computation; the grid is
%   fine enough (P.opt.H_grid / p_grid) that the interpolation error is far
%   below the differences between the methods.

modes = {'adaptive', 'weighted', 'energy', 'multiobjective', 'dynamic', 'maxmin'};
Hg = P.opt.H_grid;
pg = P.opt.p_grid;
nH = numel(Hg); np = numel(pg);
pw = 10.^((pg - 30) / 10);
th = 10^(P.relay.psi_th_dB / 10);
th_a = psi_th_adapt(th, P.relay.k_adapt, P.mob.omega2_sv, P.mob.omega2_Dv, P.relay.v_ref2);
lo = log10(P.sim.outage_floor);
S.modes = modes;
S.H = Hg; S.p = pg; S.cfg = cfg; S.W = W;
S.logPout = zeros(numel(modes), nH, np);
S.cap = zeros(nH, np); S.Ptot = S.cap; S.Ph = S.cap;

% direct S-D link (independent of H) for the dynamic mode

od.metrics = false; od.psi_th = th;
drc = analytic_sweep(make_config('direct'), W, P, pg, od);
for iH = 1:nH
    Pc = P;
    Pc.geo.H_uav = Hg(iH);
    o.metrics = true; o.psi_th = th;
    r = analytic_sweep(cfg, W, Pc, pg, o);
    mm = r.outage;
    % adaptive (mode 1): first path whose weakest hop reaches psi_th_adapt,
    % judged at the nominal psi_th so that all modes are compared on the same
    % outage event: Pout = sum_g qa^(g-1) (q - qa) + qa^N, with q, qa the
    % single-path outage at psi_th and psi_th_adapt (identical paths)
    c1 = cfg; c1.N = 1;
    o1.metrics = false; o1.psi_th = [th; th_a];
    r1 = analytic_sweep(c1, W, Pc, pg, o1);
    q = r1.outage(1, :); qa = r1.outage(2, :);
    pa = qa.^cfg.N;
    for gg = 1:cfg.N
        pa = pa + qa.^(gg - 1) .* max(q - qa, 0);
    end
    S.logPout(1, iH, :) = max(log10(pa), lo);
    S.logPout(2, iH, :) = max(log10(relay_mode_outage('weighted', cfg, W, Pc, pg)), lo);
    S.logPout(3, iH, :) = max(log10(mm), lo);                     % energy (= max-min, identical paths)
    S.logPout(4, iH, :) = max(log10(mm), lo);                     % multi-objective (idem)
    S.logPout(5, iH, :) = max(log10(mm .* drc.outage), lo);       % dynamic
    S.logPout(6, iH, :) = max(log10(mm), lo);                     % plain max-min
    S.cap(iH, :) = r.cap;
    ee = energy_eff(r.cap, cfg, Pc, pw);
    S.Ptot(iH, :) = P.energy.B_Hz * r.cap ./ ee;
    % SLIPT: every UAV that receives (n_uav of them) harvests on its incoming hop
    hops = r.hops;
    if cfg.M == 1
        n_uav = cfg.N * cfg.via_uav;
        hin = 1;
    else
        n_uav = cfg.N * (cfg.M - 1);
        hin = 1:cfg.M - 1;
    end
    ph = zeros(1, np);
    for h = hin
        ph = ph + slipt_power(hops(h), pw, P);
    end
    S.Ph(iH, :) = ph / numel(hin) * n_uav;
end
S.EE_max = max(max(P.energy.B_Hz * S.cap ./ S.Ptot));     % normalisation of the EE term
S.logPout2 = cell(1, numel(modes));                         % 2-D tables for opt_eval
for k = 1:numel(modes)
    S.logPout2{k} = reshape(S.logPout(k, :, :), nH, np);
end
end
