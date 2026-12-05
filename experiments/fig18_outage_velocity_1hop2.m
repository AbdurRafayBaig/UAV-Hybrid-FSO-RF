function fig18_outage_velocity_1hop2(P)
%FIG18_OUTAGE_VELOCITY_1HOP2  Paper Fig. 18: relay modes vs velocity variance, one hop with two UAV relays.
if nargin < 1, P = default_params(); end
fig_modes_vs_velocity('fig18_outage_velocity_1hop2', '1hop_2', P);
end
