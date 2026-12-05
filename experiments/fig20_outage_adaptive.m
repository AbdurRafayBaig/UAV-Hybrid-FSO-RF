function fig20_outage_adaptive(P)
%FIG20_OUTAGE_ADAPTIVE  Paper Fig. 20: adaptive SNR-threshold relay selection (mode 1) vs power.
%   Velocity variances omega_sv^2 = omega_Dv^2 = P.relay.omega2_adapt set the threshold (Eq. 71).
if nargin < 1, P = default_params(); end
P.mob.omega2_sv = P.relay.omega2_adapt;
P.mob.omega2_Dv = P.relay.omega2_adapt;
fig_mode_vs_power('fig20_outage_adaptive', 'adaptive', 'Adaptive SNR Threshold-Based UAV Relay Selection', P);
end
