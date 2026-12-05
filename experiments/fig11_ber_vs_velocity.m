function fig11_ber_vs_velocity(P)
%FIG11_BER_VS_VELOCITY  Paper Fig. 11: average BER vs UAV velocity variance, omega_Dv^2 = 10.
%
%   One-hop UAV relay link (1 km), 0 dBm, m = 2, QPSK, five weathers
%   (clear, heavy dust, light / moderate / heavy fog). Mobility acts through
%   the pointing jitter (Eq. 22-23) on FSO and the Doppler penalty
%   (Eq. 69-70) on RF.
if nargin < 1, P = default_params(); end
P.mob.omega2_Dv = 10;
w2 = 0:2:40;
w2_mc = 0:10:40;
wn = {'clear', 'dust', 'light_fog', 'moderate_fog', 'fog'};
cfg = make_config('custom', 1, 1, 'one-hop UAV relay');
cfg.via_uav = true;
kmod = find(strcmp(P.mod.list, P.mod.hybrid));
Yan = zeros(numel(wn), numel(w2)); Ymc = NaN(numel(wn), numel(w2_mc)); labels = cell(1, numel(wn));
for i = 1:numel(wn)
    W = weather_table(wn{i});
    labels{i} = W.label;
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
plot_curves(ax, w2, Yan, labels, w2_mc, Ymc, P.sim.N_mc, struct('floor', 1e-30, 'legend_loc', 'southeast'));
xlabel(ax, '\omega^2_{sv} (UAV velocity variance, m^2/s^2)');
ylabel(ax, sprintf('Average BER (%s)', P.mod.hybrid));
title(ax, '\omega^2_{Dv} = 10, P_{tx} = 0 dBm, m = 2');
[h, d] = sweep_csv('omega2_sv', w2, wn, Yan, w2_mc, Ymc);
save_figure(fig, 'fig11_ber_vs_velocity', h, d);
close(fig);
end
