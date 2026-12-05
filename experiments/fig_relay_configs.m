function out = fig_relay_configs(figname, metric, D_rx, m, P)
%FIG_RELAY_CONFIGS  Figs. 13-16: BER or outage vs power for the relay configurations.
%
%   Configurations (paper legends): direct link; one hop with two UAV
%   relays; three hops with one / four relays per hop; five hops with two
%   relays per hop. Clear air, end-to-end distance P.geo.D_sd (1 km),
%   aperture diameter D_rx [m], Nakagami m.

P.fso.D_rx = D_rx;
P.rf.m = m;
names = {'direct', '1hop_2', '3hop_1', '3hop_4', '5hop_2'};
W = weather_table('clear');
np = numel(P.sim.P_dBm);
Yan = zeros(numel(names), np); Ymc = []; labels = cell(1, numel(names));
kmod = find(strcmp(P.mod.list, P.mod.hybrid));
for i = 1:numel(names)
    cfg = make_config(names{i});
    labels{i} = cfg.label;
    S = run_sweep(cfg, W, P, true);
    if strcmp(metric, 'ber')
        Yan(i, :) = S.an.ber(kmod, :);
        if ~isempty(S.mc), Ymc(i, :) = S.mc.ber(kmod, :); end %#ok<AGROW>
    else
        Yan(i, :) = S.an.outage;
        if ~isempty(S.mc), Ymc(i, :) = S.mc.outage; end %#ok<AGROW>
    end
end
[fig, ax] = new_figure();
plot_curves(ax, P.sim.P_dBm, Yan, labels, P.sim.P_mc_dBm, Ymc, P.sim.N_mc, ...
            struct('floor', P.sim.outage_floor));
xlabel(ax, 'Transmission Power (dBm)');
if strcmp(metric, 'ber')
    ylabel(ax, sprintf('BER (%s)', P.mod.hybrid));
else
    ylabel(ax, 'Outage Probability');
end
title(ax, sprintf('Relay configurations, D = %g cm, m = %d (clear air)', 100 * D_rx, m));
[h, d] = sweep_csv('P_dBm', P.sim.P_dBm, names, Yan, P.sim.P_mc_dBm, Ymc);
save_figure(fig, figname, h, d);
close(fig);
out.Yan = Yan;
end
