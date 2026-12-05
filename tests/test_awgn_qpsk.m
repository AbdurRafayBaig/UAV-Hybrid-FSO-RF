function test_awgn_qpsk()
%TEST_AWGN_QPSK  FSO only, no attenuation, turbulence or pointing error -> QPSK BER = Q(sqrt(SNR)).
P = default_params();
P.fso.Cn2 = 0;               % no turbulence
P.fso.sigma_pe = 0;          % no pointing error (k_e = A0)
P.fso.fov = 1;               % AoA always inside the FOV (p_aoa = 0)
W = weather_table('clear');
W.fso_table_dBkm = 0;        % no attenuation
W.Cn2 = 0;
F = fso_link(1000, 'sd', W, P);
assert(F.kl == 1 && F.p_aoa < 1e-300 && strcmp(F.turb.model, 'NONE'));

W0 = 1e-3 * 10^(-25/20);     % gives a mean SNR in the useful range
psi = F.snr_1mW * (W0 / 1e-3)^2 * F.pe.A0^2;

% Monte-Carlo samples are deterministic and equal psi
X = fso_gain_samples(F, 1000);
check_close(F.snr_1mW * (W0 / 1e-3)^2 * X.^2, psi * ones(1000, 1), 1e-12, 'deterministic SNR');

% analytical CDF is a step at psi
Tab = fso_gain_table(F);
check_close(fso_cdf(psi * [0.99 1.01], F, Tab, W0), [0 1], 1e-12, 'step CDF');

% BER from the CDF identity on a fine grid equals Q(sqrt(psi))
g = linspace(1e-6, psi + 200, 2000001).';     % far beyond psi, where Pe ~ 0
Fg = double(g >= psi);
mt = cdf_metrics(g, Fg, {'QPSK'}, 'paper');
Q = 0.5 * erfc(sqrt(psi / 2));
check_close(mt.ber, Q, 1e-3, 'AWGN QPSK BER');
end
