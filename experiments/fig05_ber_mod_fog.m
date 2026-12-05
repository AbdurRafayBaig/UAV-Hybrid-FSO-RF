function fig05_ber_mod_fog(P)
%FIG05_BER_MOD_FOG  Paper Fig. 5: BER of the modulation schemes, heavy fog.
if nargin < 1, P = default_params(); end
fig_modulation_ber('fig05_ber_mod_fog', 'fog', 'c', P);
end
