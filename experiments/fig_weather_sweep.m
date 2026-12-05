function out = fig_weather_sweep(figname, metric, m, P)
%FIG_WEATHER_SWEEP  Figs. 7-10: hybrid BER or outage vs power for the four weathers.
%
%   metric 'ber' (P.mod.hybrid modulation) or 'outage' (threshold
%   P.relay.psi_th_dB); m = Nakagami parameter. Direct 1 km hybrid link.

P.rf.m = m;
wn = {'clear', 'dust', 'fog', 'rain'};
cfg = make_config('direct');
np = numel(P.sim.P_dBm);
Yan = zeros(4, np); Ymc = []; labels = cell(1, 4);
kmod = find(strcmp(P.mod.list, P.mod.hybrid));
for i = 1:4
    W = weather_table(wn{i});
    labels{i} = W.label;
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
plot_curves(ax, P.sim.P_dBm, Yan, labels, P.sim.P_mc_dBm, Ymc, P.sim.N_mc, struct('floor', 1e-30));
xlabel(ax, 'Transmission Power (dBm)');
if strcmp(metric, 'ber')
    ylabel(ax, sprintf('BER (%s)', P.mod.hybrid));
    title(ax, sprintf('Hybrid FSO/RF BER, m = %d', m));
else
    ylabel(ax, 'Outage Probability');
    title(ax, sprintf('Hybrid FSO/RF outage (\\Psi_{th} = %g dB), m = %d', P.relay.psi_th_dB, m));
end
[h, d] = sweep_csv('P_dBm', P.sim.P_dBm, wn, Yan, P.sim.P_mc_dBm, Ymc);
save_figure(fig, figname, h, d);
close(fig);
out.Yan = Yan; out.Ymc = Ymc;
end
