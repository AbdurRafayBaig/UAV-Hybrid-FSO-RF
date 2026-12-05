function X = fso_gain_samples(F, n)
%FSO_GAIN_SAMPLES  n x 1 Monte-Carlo samples of k_t * k_e * k_a for one hop.
%
%   k_t  turbulence (turb_samples), unit mean
%   k_e  A0 exp(-2 r^2 / w_zeq^2), r Rayleigh: r^2 = sigma_s^2 (X1^2 + X2^2)
%   k_a  Bernoulli: 0 with probability p_aoa (Eq. 30)
%   Multiply by k_l and use Psi = Psi_bar * (k_l X)^2 to get SNR samples.

if strcmp(F.turb.model, 'NONE') || F.turb.sigR2 < 1e-12
    kt = ones(n, 1);
else
    kt = turb_samples(F.turb, n);
end
r2 = F.pe.sigma_s^2 * (randn(n, 1).^2 + randn(n, 1).^2);
ke = F.pe.A0 * exp(-2 * r2 / F.pe.wzeq^2);
ka = double(rand(n, 1) >= F.p_aoa);
X = kt .* ke .* ka;
end
