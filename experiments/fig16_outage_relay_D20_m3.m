function fig16_outage_relay_D20_m3(P)
%FIG16_OUTAGE_RELAY_D20_M3  Paper Fig. 16: outage of the UAV relay configurations, aperture 20 cm, m = 3.
if nargin < 1, P = default_params(); end
fig_relay_configs('fig16_outage_relay_D20_m3', 'outage', 0.20, 3, P);
end
