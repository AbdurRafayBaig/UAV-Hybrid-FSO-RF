function out = fig_modes_vs_velocity(figname, cfgname, P)
%FIG_MODES_VS_VELOCITY  Figs. 18-19: outage of four relay-selection modes vs UAV velocity variance.
%
%   omega_sv^2 = 0..50, omega_Dv^2 = P.relay.omega2_adapt, clear air, 0 dBm,
%   m = 2, 1 km horizontal per hop (D_sd = M km). Mobility acts on FSO
%   (pointing jitter, Eq. 22-23), on RF (Doppler, Eq. 69-70) and, for the
%   adaptive mode, on the threshold (Eq. 71).
cfg = make_config(cfgname);
P.geo.D_sd = 1000 * cfg.M;
P.mob.omega2_Dv = P.relay.omega2_adapt;
W = weather_table('clear');
w2 = 0:2:50;
w2_mc = 0:10:50;
modes = {'dynamic', 'adaptive', 'energy', 'multiobjective'};
labels = {'Dynamic Multi-Hop UAV Relay Selection', ...
          'Adaptive Threshold-Based UAV Relay Selection', ...
          'Energy-Efficient UAV Relay Selection', ...
          'Multi-Objective UAV Relay Selection'};
Yan = zeros(numel(modes), numel(w2));
Ymc = NaN(numel(modes), numel(w2_mc));
for j = 1:numel(w2)
    P.mob.omega2_sv = w2(j);
    for k = 1:numel(modes)
        Yan(k, j) = relay_mode_outage(modes{k}, cfg, W, P, 0);
    end
    jm = find(w2_mc == w2(j), 1);
    if ~isempty(jm) && P.sim.N_mc > 0
        r = mc_relay_modes(cfg, W, P, 0, P.sim.N_mc, modes);
        for k = 1:numel(modes), Ymc(k, jm) = r.(modes{k}); end
    end
end
if P.sim.N_mc == 0, Ymc = []; end
[fig, ax] = new_figure();
plot_curves(ax, w2, Yan, labels, w2_mc, Ymc, P.sim.N_mc, ...
            struct('floor', P.sim.outage_floor, 'legend_loc', 'southeast'));
xlabel(ax, '\omega^2_{sv} (UAV velocity variance, m^2/s^2)');
ylabel(ax, 'Outage Probability');
title(ax, [cfg.label ' (P_{tx} = 0 dBm, clear air, \omega^2_{Dv} = ' num2str(P.mob.omega2_Dv) ')']);
[h, d] = sweep_csv('omega2_sv', w2, modes, Yan, w2_mc, Ymc);
save_figure(fig, figname, h, d);
close(fig);
out.Yan = Yan;
end
