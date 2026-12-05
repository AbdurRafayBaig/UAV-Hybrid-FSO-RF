function fig21_outage_weighted(P)
%FIG21_OUTAGE_WEIGHTED  Paper Fig. 21: weighted-SNR relay selection (mode 2) vs power.
if nargin < 1, P = default_params(); end
fig_mode_vs_power('fig21_outage_weighted', 'weighted', 'Weighted SNR Relay UAV Selection', P);
end
