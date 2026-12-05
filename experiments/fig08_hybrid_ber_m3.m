function fig08_hybrid_ber_m3(P)
%FIG08_HYBRID_BER_M3  Paper Fig. 8: hybrid FSO/RF BER vs power, four weathers, m = 3.
if nargin < 1, P = default_params(); end
fig_weather_sweep('fig08_hybrid_ber_m3', 'ber', 3, P);
end
