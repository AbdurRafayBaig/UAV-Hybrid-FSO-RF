function fig07_hybrid_ber_m2(P)
%FIG07_HYBRID_BER_M2  Paper Fig. 7: hybrid FSO/RF BER vs power, four weathers, m = 2.
if nargin < 1, P = default_params(); end
fig_weather_sweep('fig07_hybrid_ber_m2', 'ber', 2, P);
end
