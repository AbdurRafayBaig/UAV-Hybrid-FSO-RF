function fig12_snr_vs_altitude(P)
%FIG12_SNR_VS_ALTITUDE  Paper Fig. 12: link SNR vs UAV altitude (200-1000 m), four weathers.
%
%   Single UAV relay S -> R -> D, 1 km horizontal per hop (D_sd = 2 km),
%   0 dBm, m = 2. Plotted: mean end-to-end hybrid SNR E[Psi_eq] in dB.
%   The slant ranges of Eq. 1 grow with altitude, so the SNR falls, as in
%   the paper's figure (its text claims the opposite; README "Deviations").
if nargin < 1, P = default_params(); end
P.geo.D_sd = 2000;
H = 200:50:1000;
H_mc = 200:200:1000;
wn = {'clear', 'dust', 'fog', 'rain'};
cfg = make_config('2hop_1');
Yan = zeros(4, numel(H)); Ymc = NaN(4, numel(H_mc)); labels = cell(1, 4);
for i = 1:4
    W = weather_table(wn{i});
    labels{i} = W.label;
    for j = 1:numel(H)
        P.geo.H_uav = H(j);
        r = analytic_sweep(cfg, W, P, 0);
        Yan(i, j) = 10 * log10(r.mean_snr);
        jm = find(H_mc == H(j), 1);
        if ~isempty(jm) && P.sim.N_mc > 0
            m = mc_sweep(cfg, W, P, 0, P.sim.N_mc);
            Ymc(i, jm) = 10 * log10(m.mean_snr);
        end
    end
end
if P.sim.N_mc == 0, Ymc = []; end
[fig, ax] = new_figure();
% linear y-axis (dB values); MC markers are drawn for every point
plot_curves(ax, H, Yan, labels, H_mc, Ymc, P.sim.N_mc, ...
            struct('log', false, 'mc_all', true, 'legend_loc', 'northeast'));
xlabel(ax, 'UAV Altitude (m)');
ylabel(ax, 'Mean end-to-end SNR (dB)');
title(ax, 'Single UAV relay, 1 km per hop, P_{tx} = 0 dBm');
[h, d] = sweep_csv('H_uav_m', H, wn, Yan, H_mc, Ymc);
save_figure(fig, 'fig12_snr_vs_altitude', h, d);
close(fig);
end
