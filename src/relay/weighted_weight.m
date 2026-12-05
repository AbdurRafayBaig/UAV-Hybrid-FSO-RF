function wF = weighted_weight(hop, pw)
%WEIGHTED_WEIGHT  FSO weight of the weighted-SNR relay mode (mode 2, Eq. 78-80).
%
%   wF = WEIGHTED_WEIGHT(hop, pw) returns w_F in [0, 1]; the RF weight is 1 - wF
%   and the hop metric is Psi_w = wF Psi_FSO + (1 - wF) Psi_RF.
%
%   The paper writes w0 = 1 + gamma/gamma_ref and w_m = 1 - w0 = -gamma/gamma_ref,
%   which makes the RF weight negative for any gamma > 0 (README
%   "Deviations"). We keep the idea (the FSO weight grows with the FSO
%   quality gamma relative to a reference gamma_ref) but normalise it:
%       wF = gamma / (gamma + gamma_ref),  gamma = E[Psi_FSO], gamma_ref = E[Psi_RF]
%   so both weights lie in [0, 1] and sum to one.

[mF, mR] = hop_mean_snr(hop, pw);
wF = mF ./ (mF + mR);
wF(~isfinite(wF)) = 0.5;
end
