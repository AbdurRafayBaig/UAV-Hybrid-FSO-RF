function fig06_ber_mod_rain(P)
%FIG06_BER_MOD_RAIN  Paper Fig. 6: BER of the modulation schemes, heavy rain.
if nargin < 1, P = default_params(); end
fig_modulation_ber('fig06_ber_mod_rain', 'rain', 'd', P);
end
