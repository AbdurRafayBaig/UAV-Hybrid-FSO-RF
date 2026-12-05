function fig14_ber_relay_D30_m2(P)
%FIG14_BER_RELAY_D30_M2  Paper Fig. 14: BER of the UAV relay configurations, aperture 30 cm, m = 2.
if nargin < 1, P = default_params(); end
fig_relay_configs('fig14_ber_relay_D30_m2', 'ber', 0.30, 2, P);
end
