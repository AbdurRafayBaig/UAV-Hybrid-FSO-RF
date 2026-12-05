function [mF, mR] = hop_mean_snr(hop, pw)
%HOP_MEAN_SNR  Average FSO and RF SNR of one hop (used by the weighted-SNR mode).
%
%   [mF, mR] = HOP_MEAN_SNR(hop, pw)
%     hop  one element of build_path (fields fso, rf)
%     pw   transmit power per link [W] (scalar or vector)
%
%   FSO: E[Psi] = Psi_1mW (W0/1mW)^2 k_l^2 E[k_t^2] E[k_e^2] E[k_a^2] with
%        E[k_t^2] = 1 + SI (unit-mean turbulence),
%        E[k_e^2] = A0^2 xi^2/(xi^2 + 2)  (r^2 exponential, mean 2 sigma_s^2),
%        E[k_a^2] = 1 - p_aoa.
%   RF : E[Psi0] = snr_per_W * Wm (before the Doppler penalty).

F = hop.fso;
if strcmp(F.turb.model, 'NONE')
    mt = 1;
else
    mt = 1 + F.turb.SI;
end
xi2 = F.pe.xi^2;
if isinf(xi2)
    me = F.pe.A0^2;
else
    me = F.pe.A0^2 * xi2 / (xi2 + 2);
end
mF = F.snr_1mW * (pw / 1e-3).^2 * F.kl^2 * mt * me * (1 - F.p_aoa);
mR = hop.rf.snr_per_W * pw;
end
