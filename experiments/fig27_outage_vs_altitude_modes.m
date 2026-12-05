function fig27_outage_vs_altitude_modes(P)
%FIG27_OUTAGE_VS_ALTITUDE_MODES  Paper Fig. 27: outage vs UAV altitude for four relay-selection modes.
%
%   Three hops, one UAV relay per hop, 1 km horizontal per hop (D_sd = 3 km),
%   clear air, 0 dBm, m = 2, UAV/destination velocity variance
%   P.relay.omega2_adapt (used by the adaptive threshold and by the channel).
%   With one relay per hop, modes 3 and 4 have no choice and coincide
%   (the paper's figure also shows these two curves on top of each other).
if nargin < 1, P = default_params(); end
P.geo.D_sd = 3000;
P.mob.omega2_sv = P.relay.omega2_adapt;
P.mob.omega2_Dv = P.relay.omega2_adapt;
H = 100:25:1000;
cfg = make_config('3hop_1');
W = weather_table('clear');
modes = {'adaptive', 'energy', 'dynamic', 'multiobjective'};
labels = {'Adaptive SNR Threshold-Based UAV Relay Selection', ...
          'Energy-Efficient UAV Relay Selection', ...
          'Dynamic Multi-Hop UAV Relay Selection', ...
          'Multi-Objective UAV Relay Selection'};
Y = zeros(numel(modes), numel(H));
for j = 1:numel(H)
    P.geo.H_uav = H(j);
    for k = 1:numel(modes)
        Y(k, j) = relay_mode_outage(modes{k}, cfg, W, P, 0);
    end
end
[fig, ax] = new_figure();
plot_curves(ax, H / 1000, Y, labels, [], [], 0, ...
            struct('floor', P.sim.outage_floor, 'legend_loc', 'southeast'));
xlabel(ax, 'UAV Altitude (km)');
ylabel(ax, 'Outage Probability');
title(ax, 'Three hops, one UAV relay per hop (P_{tx} = 0 dBm, clear air)');
[h, d] = sweep_csv('H_uav_km', H / 1000, modes, Y, [], []);
save_figure(fig, 'fig27_outage_vs_altitude_modes', h, d);
close(fig);
end
