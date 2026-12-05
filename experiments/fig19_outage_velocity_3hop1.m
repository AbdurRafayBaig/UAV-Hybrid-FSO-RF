function fig19_outage_velocity_3hop1(P)
%FIG19_OUTAGE_VELOCITY_3HOP1  Paper Fig. 19: relay modes vs velocity variance, three hops with one UAV relay per hop.
if nargin < 1, P = default_params(); end
fig_modes_vs_velocity('fig19_outage_velocity_3hop1', '3hop_1', P);
end
