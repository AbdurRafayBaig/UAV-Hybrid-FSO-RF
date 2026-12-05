function out = fig_mode_vs_power(figname, mode, ttl, P, with_baseline)
%FIG_MODE_VS_POWER  Figs. 20-24: outage vs transmit power of one relay-selection mode
%   for the paper's relay configurations (clear air, m = 2, 1 km per hop).
%
%   with_baseline  true adds the non-adaptive reference (Fig. 23): a single
%                  fixed UAV relay (S-R-D), no path selection.
%   out.Yan, out.names, out.cfgs and out.P_dBm are returned for Fig. 22(b).
if nargin < 5, with_baseline = false; end
P_dBm = -30:2:40;
P_mc = -30:10:40;
names = {'5hop_2', '3hop_4', '3hop_1', '1hop_2', '2hop_2p1b'};
W = weather_table('clear');
labels = {}; Yan = []; Ymc = []; cfgs = {};
for i = 1:numel(names)
    cfg = make_config(names{i});
    Pc = P;
    Pc.geo.D_sd = 1000 * cfg.M;
    cfgs{end + 1} = cfg; %#ok<AGROW>
    labels{end + 1} = cfg.label; %#ok<AGROW>
    Yan(end + 1, :) = relay_mode_outage(mode, cfg, W, Pc, P_dBm); %#ok<AGROW>
    if P.sim.N_mc > 0
        r = mc_relay_modes(cfg, W, Pc, P_mc, P.sim.N_mc, {mode});
        Ymc(end + 1, :) = r.(mode); %#ok<AGROW>
    end
end
if with_baseline
    cfg = make_config('2hop_1');
    Pc = P;
    Pc.geo.D_sd = 2000;
    names{end + 1} = 'baseline';
    cfgs{end + 1} = cfg;
    labels{end + 1} = 'Baseline (fixed single relay, no selection)';
    Yan(end + 1, :) = relay_mode_outage('baseline', cfg, W, Pc, P_dBm);
    if P.sim.N_mc > 0
        r = mc_relay_modes(cfg, W, Pc, P_mc, P.sim.N_mc, {'baseline'});
        Ymc(end + 1, :) = r.baseline;
    end
end
[fig, ax] = new_figure();
plot_curves(ax, P_dBm, Yan, labels, P_mc, Ymc, P.sim.N_mc, ...
            struct('floor', P.sim.outage_floor));
xlabel(ax, 'Transmit power (dBm)');
ylabel(ax, 'Outage probability');
title(ax, ttl);
[h, d] = sweep_csv('P_dBm', P_dBm, names, Yan, P_mc, Ymc);
save_figure(fig, figname, h, d);
close(fig);
out.Yan = Yan;
out.names = names;
out.cfgs = cfgs;
out.labels = labels;
out.P_dBm = P_dBm;
end
