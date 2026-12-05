function out = fig_direct_vs_5hop(figname, field, values, legend_fmt, P)
%FIG_DIRECT_VS_5HOP  Figs. 17 and 25: outage of the direct link vs five hops x two relays.
%
%   Varies one FSO parameter (P.fso.(field) over values), clear air, m = 2.
%   End-to-end distance 5 km so that the five-hop path has the 1 km hops of
%   Table 2; this also explains why the paper's direct link stays near
%   1e-1..1e-2 (README "Deviations").

P.geo.D_sd = 5000;
cfgs = {make_config('direct'), make_config('5hop_2')};
short = {'Hybrid Direct Link', 'Five Hops with Two UAV Relays per Hop'};
W = weather_table('clear');
Yan = []; Ymc = []; labels = {}; names = {};
for v = values
    P.fso.(field) = v;
    for c = 1:2
        S = run_sweep(cfgs{c}, W, P, true);
        Yan(end + 1, :) = S.an.outage; %#ok<AGROW>
        if ~isempty(S.mc), Ymc(end + 1, :) = S.mc.outage; end %#ok<AGROW>
        labels{end + 1} = sprintf([legend_fmt '; %s'], v, short{c}); %#ok<AGROW>
        names{end + 1} = sprintf('%s=%g %s', field, v, cfgs{c}.name); %#ok<AGROW>
    end
end
[fig, ax] = new_figure();
plot_curves(ax, P.sim.P_dBm, Yan, labels, P.sim.P_mc_dBm, Ymc, P.sim.N_mc, ...
            struct('floor', P.sim.outage_floor));
xlabel(ax, 'Transmitted power (dBm)');
ylabel(ax, 'Outage Probability');
title(ax, 'Direct link vs five hops x two relays (5 km, clear air, m = 2)');
[h, d] = sweep_csv('P_dBm', P.sim.P_dBm, names, Yan, P.sim.P_mc_dBm, Ymc);
save_figure(fig, figname, h, d);
close(fig);
out.Yan = Yan;
end
