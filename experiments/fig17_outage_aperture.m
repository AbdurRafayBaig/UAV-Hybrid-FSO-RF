function fig17_outage_aperture(P)
%FIG17_OUTAGE_APERTURE  Paper Fig. 17: outage for aperture diameters 0.1 m and 0.3 m.
if nargin < 1, P = default_params(); end
fig_direct_vs_5hop('fig17_outage_aperture', 'D_rx', [0.1 0.3], 'D = %.1f m', P);
end
