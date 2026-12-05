function fig04_ber_mod_dust(P)
%FIG04_BER_MOD_DUST  Paper Fig. 4: BER of the modulation schemes, heavy dust/sand storm.
if nargin < 1, P = default_params(); end
fig_modulation_ber('fig04_ber_mod_dust', 'dust', 'b', P);
end
