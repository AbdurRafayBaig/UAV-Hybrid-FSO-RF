function fig25_outage_pointing(P)
%FIG25_OUTAGE_POINTING  Paper Fig. 25: outage for pointing-error std 0.2 m and 0.5 m.
if nargin < 1, P = default_params(); end
fig_direct_vs_5hop('fig25_outage_pointing', 'sigma_pe', [0.5 0.2], '\\sigma_s = %.1f m', P);
end
