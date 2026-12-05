function test_rayleigh_rf()
%TEST_RAYLEIGH_RF  RF only with m = 1 -> Rayleigh closed form for QPSK BER and capacity.
P = default_params();
P.rf.m = 1;
W = weather_table('clear');
R = rf_link(1000, 'sd', W, P);
g = logspace(log10(P.sim.gamma_min), log10(P.sim.gamma_max), P.sim.n_gamma).';
for gbar_dB = [0 10 20 30]
    Wm = 10^(gbar_dB / 10) / R.snr_per_W;              % power giving this mean SNR
    gb = R.snr_per_W * Wm;
    mt = cdf_metrics(g, rf_cdf(g, R, Wm), {'QPSK'}, 'paper');
    ber_cf = 0.5 * (1 - sqrt(gb / (2 + gb)));          % Q(sqrt(g)) averaged over exp(gb)
    check_close(mt.ber, ber_cf, 2e-3, sprintf('Rayleigh BER at %g dB', gbar_dB));
    % capacity: E[log2(1+g)] = exp(1/gb) E1(1/gb) / ln 2
    cap_cf = exp(1 / gb) * expint(1 / gb) / log(2);
    check_close(mt.cap, cap_cf, 2e-3, sprintf('Rayleigh capacity at %g dB', gbar_dB));
end
end
