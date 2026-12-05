function Fsc = sc_cdf(F_fso, F_rf)
%SC_CDF  CDF of the selection-combining hybrid SNR (Eq. 67-68).
%
%   Psi_SC = max(Psi_FSO, Psi_RF). With independent FSO and RF channels,
%   F_SC(g) = P(Psi_FSO <= g, Psi_RF <= g) = F_FSO(g) * F_RF(g).

Fsc = F_fso .* F_rf;
end
