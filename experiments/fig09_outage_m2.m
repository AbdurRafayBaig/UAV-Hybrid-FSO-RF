function fig09_outage_m2(P)
%FIG09_OUTAGE_M2  Paper Fig. 9: outage probability vs power, four weathers, m = 2.
if nargin < 1, P = default_params(); end
fig_weather_sweep('fig09_outage_m2', 'outage', 2, P);
end
