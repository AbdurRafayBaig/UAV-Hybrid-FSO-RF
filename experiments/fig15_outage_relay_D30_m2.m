function fig15_outage_relay_D30_m2(P)
%FIG15_OUTAGE_RELAY_D30_M2  Paper Fig. 15: outage of the UAV relay configurations, aperture 30 cm, m = 2.
if nargin < 1, P = default_params(); end
fig_relay_configs('fig15_outage_relay_D30_m2', 'outage', 0.30, 2, P);
end
