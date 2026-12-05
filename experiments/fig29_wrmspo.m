function fig29_wrmspo(P)
%FIG29_WRMSPO  Paper Fig. 29(a-d): WRMSPO-DRS vs plain PSO, PGD and a fixed-altitude baseline.
%
%   Decision variables: common UAV altitude H in [100, 1000] m, transmit
%   power per link p in [-10, 10] dBm, and (WRMSPO-DRS only) the relay
%   mode. Objective (Eq. 103, 116): opt_eval. Model options: opt_setup
%   (HV turbulence profile, LoS blockage, mobility). The DRL baselines of
%   the paper (MAPPO, MADDPG, federated MA-DRL) are out of scope (brief,
%   Sec. 3) and replaced by PSO, PGD and a fixed-altitude design.
%
%   (a) fig29a_outage_vs_visibility : outage at each method's optimum vs
%       visibility Omega = 0.2..2 km (fog), three hops x two relays, 3 km
%   (b) fig29b_ee_vs_hops           : energy efficiency at the optimum vs
%       the number of hops (1..5), two relays per hop, 5 km, Omega = 1 km
%   (c) fig29c_residual_energy      : residual UAV battery vs mission time
%       at the optimum of each method (Omega = 1 km, three hops x two)
%   (d) fig29d_outage_vs_iterations : outage of the best point found so
%       far vs iteration (geometric mean over P.opt.n_seeds runs)
if nargin < 1, P = default_params(); end
P = opt_setup(P);
K_full = P.opt.n_iter;
P.opt.n_iter = min(200, K_full);          % (a)-(c): converged well before 200
names = {'WRMSPO-DRS', 'PSO', 'PGD', 'Fixed altitude'};
labels = {'WRMSPO-DRS (proposed, with SLIPT)', 'PSO (max-min, no SLIPT)', ...
          'PGD (Eq. 104-110, max-min)', sprintf('Fixed altitude (H = %g m, 0 dBm)', P.opt.H_fixed)};
csvn = {'WRMSPO_DRS', 'PSO', 'PGD', 'Fixed'};
fprintf('  Fig. 29: per point the analytical response surface is built first (about a minute each)\n');

%% (a) outage vs visibility
vis = [0.2 0.5 1 1.5 2];
cfg = make_config('custom', 3, 2, 'three hops x two relays');
cfg.via_uav = true;
Pa = P; Pa.geo.D_sd = 3000;
Ya = zeros(4, numel(vis)); Ha = Ya; modes_a = cell(1, numel(vis));
for j = 1:numel(vis)
    S = opt_surface(cfg, weather_from_visibility(vis(j)), Pa);
    C = opt_compare(S, Pa, Pa.opt.beta0 / vis(j), 1);
    Ya(:, j) = 10.^[C.logPout].';
    Ha(:, j) = arrayfun(@(c) c.x(1), C).';
    modes_a{j} = C(1).mode;
    fprintf('    Omega = %.1f km: H* = %s m, WRMSPO-DRS mode = %s\n', vis(j), mat2str(round(Ha(:, j).')), C(1).mode);
    if abs(vis(j) - 1) < 1e-9, S1 = S; C1 = C; end
end
[fig, ax] = new_figure();
plot_curves(ax, vis, Ya, labels, [], [], 0, struct('floor', P.sim.outage_floor, 'legend_loc', 'southwest'));
xlabel(ax, 'Visibility distance \Omega (km)');
ylabel(ax, 'Outage probability at the optimum');
title(ax, '(a) Outage vs visibility (three hops x two relays, 3 km)');
save_figure(fig, 'fig29a_outage_vs_visibility', ...
            [{'vis_km'}, strcat(csvn, '_outage'), strcat(csvn, '_H_m')], [vis.', Ya.', Ha.']);
close(fig);

%% (b) energy efficiency vs number of hops
Mh = 1:5;
Pb = P; Pb.geo.D_sd = 5000;
Wb = weather_from_visibility(1);
Yb = zeros(4, numel(Mh)); Hb = Yb;
for j = 1:numel(Mh)
    cb = make_config('custom', Mh(j), 2, sprintf('%d hops x 2', Mh(j)));
    cb.via_uav = true;
    S = opt_surface(cb, Wb, Pb);
    C = opt_compare(S, Pb, Pb.opt.beta0 / Wb.vis_km, 1);
    Yb(:, j) = [C.ee].';
    Hb(:, j) = arrayfun(@(c) c.x(1), C).';
end
[fig, ax] = new_figure();
plot_curves(ax, Mh, Yb, labels, [], [], 0, struct('floor', 1, 'legend_loc', 'northeast', 'styles', {{'--'}}));
xlabel(ax, 'Number of UAV relay hops');
ylabel(ax, 'Energy efficiency at the optimum (bits/J)');
title(ax, '(b) Energy efficiency vs hops (two relays per hop, 5 km, \Omega = 1 km)');
save_figure(fig, 'fig29b_ee_vs_hops', ...
            [{'hops'}, strcat(csvn, '_EE_bits_per_J'), strcat(csvn, '_H_m')], [Mh.', Yb.', Hb.']);
close(fig);

%% (c) residual UAV energy vs mission time (Omega = 1 km)
t_min = 0:1:40;
n_uav = cfg.N * (cfg.M - 1);
Yc = zeros(5, numel(t_min));
labc = [labels(1), {'WRMSPO-DRS without SLIPT credit'}, labels(2:4)];
xs = {C1(1).x, C1(1).x, C1(2).x, C1(3).x, C1(4).x};
use_slipt = [true false false false false];
for i = 1:5
    H = xs{i}(1); pw = 10^((xs{i}(2) - 30) / 10);
    Puav = Pa.energy.kappa_h * H^2 + cfg.N * 2 * pw + Pa.energy.P_circ_W;   % hover + Tx + circuit
    if use_slipt(i)
        Ph = interp2(S1.p, S1.H, S1.Ph, xs{i}(2), H, 'linear') / n_uav;
        Puav = Puav - Ph;
    end
    Yc(i, :) = max(0, 100 * (1 - Puav * t_min * 60 / (Pa.opt.battery_Wh * 3600)));
end
[fig, ax] = new_figure();
plot_curves(ax, t_min, Yc, labc, [], [], 0, struct('log', false, 'legend_loc', 'southwest', 'styles', {{'--', ':'}}));
xlabel(ax, 'Mission time (minutes)');
ylabel(ax, 'Average UAV residual energy (%)');
title(ax, sprintf('(c) Residual energy (battery %g Wh, \\Omega = 1 km)', Pa.opt.battery_Wh));
ylim(ax, [0 105]);
save_figure(fig, 'fig29c_residual_energy', [{'t_min'}, {'WRMSPO_DRS', 'WRMSPO_DRS_noSLIPT', 'PSO', 'PGD', 'Fixed'}], ...
            [t_min.', Yc.']);
close(fig);

%% (d) outage vs iterations (Omega = 1 km), mean over seeds
Pd = Pa; Pd.opt.n_iter = K_full;
it = 0:K_full;
L = zeros(4, numel(it));
for s = 1:P.opt.n_seeds
    C = opt_compare(S1, Pd, Pd.opt.beta0 / 1, s);
    L = L + [C.hist_logPout].' / P.opt.n_seeds;
end
Yd = 10.^L;
[fig, ax] = new_figure();
plot_curves(ax, it, Yd, labels, [], [], 0, struct('floor', P.sim.outage_floor, 'legend_loc', 'northeast'));
xlabel(ax, 'Iteration number');
ylabel(ax, 'Outage probability of the best point so far');
title(ax, sprintf('(d) Convergence (\\Omega = 1 km, mean of %d runs)', P.opt.n_seeds));
save_figure(fig, 'fig29d_outage_vs_iterations', [{'iteration'}, csvn], [it.', Yd.']);
close(fig);
end
