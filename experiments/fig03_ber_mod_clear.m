function fig03_ber_mod_clear(P)
%FIG03_BER_MOD_CLEAR  Paper Fig. 3: BER of the modulation schemes, clear air.
if nargin < 1, P = default_params(); end
fig_modulation_ber('fig03_ber_mod_clear', 'clear', 'a', P);
end
