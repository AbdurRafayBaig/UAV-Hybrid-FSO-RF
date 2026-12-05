function fig26_ber_vs_velocity_Dv(P)
%FIG26_BER_VS_VELOCITY_DV  Paper Fig. 26: average BER vs omega_sv^2 for omega_Dv^2 = 10, 15, 20.
%
%   One-hop UAV relay link (1 km), clear air, 0 dBm, m = 2, QPSK.
if nargin < 1, P = default_params(); end
w2 = 0:2:40;
w2_mc = 0:10:40;
wd = [10 15 20];
cfg = make_config('custom', 1, 1, 'one-hop UAV relay');
cfg.via_uav = true;
W = weather_table('clear');
kmod = find(strcmp(P.mod.list, P.mod.hybrid));
Yan = zeros(numel(wd), numel(w2)); Ymc = NaN(numel(wd), numel(w2_mc));
labels = cell(1, numel(wd)); names = labels;
for i = 1:numel(wd)
    P.mob.omega2_Dv = wd(i);
    labels{i} = ['\omega^2_{Dv} = ' num2str(wd(i))];
    names{i} = sprintf('omega2_Dv=%g', wd(i));
    for j = 1:numel(w2)
        P.mob.omega2_sv = w2(j);
        r = analytic_sweep(cfg, W, P, 0);
        Yan(i, j) = r.ber(kmod);
        jm = find(w2_mc == w2(j), 1);
        if ~isempty(jm) && P.sim.N_mc > 0
            m = mc_sweep(cfg, W, P, 0, P.sim.N_mc);
            Ymc(i, jm) = m.ber(kmod);
        end
    end
end
if P.sim.N_mc == 0, Ymc = []; end
[fig, ax] = new_figure();
plot_curves(ax, w2, Yan, labels, w2_mc, Ymc, P.sim.N_mc, struct('floor', 1e-30, 'legend_loc', 'northwest'));
xlabel(ax, '\omega^2_{sv} (m^2/s^2)');
ylabel(ax, sprintf('Average BER (%s)', P.mod.hybrid));
title(ax, 'BER vs \omega^2_{sv} for various \omega^2_{Dv} (clear air, 0 dBm)');
[h, d] = sweep_csv('omega2_sv', w2, names, Yan, w2_mc, Ymc);
save_figure(fig, 'fig26_ber_vs_velocity_Dv', h, d);
close(fig);
end
