function Psi = rf_snr_samples(R, Wm_W, Z2)
%RF_SNR_SAMPLES  Instantaneous RF SNR samples, including the Doppler penalty.
%
%   Psi = RF_SNR_SAMPLES(R, Wm_W, Z2)
%     Z2  n x 1 samples of the normalised Nakagami power z^2 ~ Gamma(m,1/m)
%         (draw with rand_gamma(m, n)/m and reuse across power points).

Psi0 = R.snr_per_W * Wm_W * Z2;
S = R.S;
Psi = Psi0 * S ./ (1 + Psi0 * (1 - S));
end
