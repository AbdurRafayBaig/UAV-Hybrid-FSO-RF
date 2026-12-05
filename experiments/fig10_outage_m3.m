function fig10_outage_m3(P)
%FIG10_OUTAGE_M3  Paper Fig. 10: outage probability vs power, four weathers, m = 3.
if nargin < 1, P = default_params(); end
fig_weather_sweep('fig10_outage_m3', 'outage', 3, P);
end
