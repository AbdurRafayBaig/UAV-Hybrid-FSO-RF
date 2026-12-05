function test_maxmin_mc()
%TEST_MAXMIN_MC  Eq. 90 matches Monte-Carlo for N = 2, M = 2 at moderate SNR (outage, BER, capacity).
P = default_params();
P.geo.D_sd = 2000;
cfg = make_config('custom', 2, 2);
cfg.via_uav = true;
W = weather_table('rain');
Pd = [-25 -20 -15];
an = analytic_sweep(cfg, W, P, Pd);
mc = mc_sweep(cfg, W, P, Pd, 1e6);
ok = mc.outage * mc.Nmc >= 300;           % enough events for a 5 % check
assert(any(ok), 'no power point with a measurable outage');
check_close(an.outage(ok), mc.outage(ok), 0.05, 'Eq. 90 outage vs MC');
check_close(an.ber(1, :), mc.ber(1, :), 0.05, 'max-min QPSK BER vs MC');
check_close(an.cap, mc.cap, 0.01, 'max-min capacity vs MC');

% the paper's Eq. 74 form 1-[prod(1-F)]^N must NOT be used: it grows with N
Fh = [0.1 0.2];
paper_typo = @(N) 1 - prod(1 - Fh)^N;
assert(paper_typo(4) > paper_typo(1), 'sanity');
assert(eq_snr_cdf(Fh, 4) < eq_snr_cdf(Fh, 1), 'Eq. 90 must decrease with N');
end
