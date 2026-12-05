function fig13_ber_relay_D20_m2(P)
%FIG13_BER_RELAY_D20_M2  Paper Fig. 13: BER of the UAV relay configurations, aperture 20 cm, m = 2.
if nargin < 1, P = default_params(); end
fig_relay_configs('fig13_ber_relay_D20_m2', 'ber', 0.20, 2, P);
end
