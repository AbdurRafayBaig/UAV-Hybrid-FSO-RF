function fig23_outage_multiobjective(P)
%FIG23_OUTAGE_MULTIOBJECTIVE  Paper Fig. 23: multi-objective relay selection (mode 4) vs power, with a non-adaptive baseline.
if nargin < 1, P = default_params(); end
fig_mode_vs_power('fig23_outage_multiobjective', 'multiobjective', 'Multi-Objective Relay UAV Selection', P, true);
end
