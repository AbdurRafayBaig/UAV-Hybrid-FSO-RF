function S = run_sweep(cfg, W, P, with_mc)
%RUN_SWEEP  Analytical sweep over P.sim.P_dBm plus Monte-Carlo at P.sim.P_mc_dBm.
%
%   S = RUN_SWEEP(cfg, W, P, with_mc)
%     S.an  result of analytic_sweep (all metrics)
%     S.mc  result of mc_sweep (empty if with_mc is false or P.sim.N_mc = 0)

if nargin < 4, with_mc = true; end
S.an = analytic_sweep(cfg, W, P, P.sim.P_dBm);
S.mc = [];
if with_mc && P.sim.N_mc > 0
    S.mc = mc_sweep(cfg, W, P, P.sim.P_mc_dBm, P.sim.N_mc);
end
end
