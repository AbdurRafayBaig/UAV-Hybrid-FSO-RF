function F = hop_cdf(g, hop, pw)
%HOP_CDF  CDF of the hybrid (selection-combining) SNR of one hop, with blockage.
%
%   F = HOP_CDF(g, hop, pw)
%     g    SNR values (linear), hop one element of build_path, pw power [W]
%   Line-of-sight (probability hop.pLoS):  F_SC = F_FSO F_RF        (Eq. 68)
%   Blocked (1 - pLoS): the FSO beam is cut (Psi_FSO = 0) and the RF link
%   has the extra NLoS loss (hop.rf_nlos), so F = F_RF,NLoS.
%   With P.geo.blockage = 'none', pLoS = 1 and this is exactly Eq. 68.

F = sc_cdf(fso_cdf(g, hop.fso, hop.tab, pw), rf_cdf(g, hop.rf, pw));
if hop.pLoS < 1
    F = hop.pLoS * F + (1 - hop.pLoS) * rf_cdf(g, hop.rf_nlos, pw);
end
end
