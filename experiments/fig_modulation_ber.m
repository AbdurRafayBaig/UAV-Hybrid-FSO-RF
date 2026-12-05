function S = fig_modulation_ber(figname, wname, letter, P)
%FIG_MODULATION_BER  Figs. 3-6: BER of QPSK, D-QPSK, pi/4-DQPSK, 16-QAM vs power.
%
%   Direct 1 km hybrid FSO/RF link (selection combining), Nakagami m = P.rf.m,
%   in the weather case wname. Lines: analytical (CDF integral); x: MC.

W = weather_table(wname);
cfg = make_config('direct');
S = run_sweep(cfg, W, P, true);
order = [1 3 4 2];                          % QPSK, D-QPSK, pi/4-DQPSK, 16-QAM (paper legend order)
names = P.mod.list(order);
names = strrep(names, 'pi/4', '\pi/4');     % TeX label (MATLAB and Octave)
Ymc = [];
if ~isempty(S.mc), Ymc = S.mc.ber(order, :); end

[fig, ax] = new_figure();
plot_curves(ax, S.an.P_dBm, S.an.ber(order, :), names, P.sim.P_mc_dBm, Ymc, P.sim.N_mc, ...
            struct('floor', 1e-30, 'legend_loc', 'southwest'));
xlabel(ax, 'Transmission Power (dBm)');
ylabel(ax, 'BER');
title(ax, sprintf('(%s) %s, m = %d', letter, W.label, P.rf.m));
[h, d] = sweep_csv('P_dBm', S.an.P_dBm, P.mod.list(order), S.an.ber(order, :), P.sim.P_mc_dBm, Ymc);
save_figure(fig, figname, h, d);
close(fig);
end
