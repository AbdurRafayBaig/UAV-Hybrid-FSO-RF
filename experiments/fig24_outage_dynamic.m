function fig24_outage_dynamic(P)
%FIG24_OUTAGE_DYNAMIC  Paper Fig. 24: dynamic multi-hop relay selection (mode 5) vs power.
if nargin < 1, P = default_params(); end
fig_mode_vs_power('fig24_outage_dynamic', 'dynamic', 'Dynamic Multi-Hop UAV Relay Selection', P);
end
