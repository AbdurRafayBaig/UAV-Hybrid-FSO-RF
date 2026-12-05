function test_relay_modes_mc()
%TEST_RELAY_MODES_MC  Analytical outage of every relay-selection mode vs Monte-Carlo (Phase B).
%
%   Two hops x three paths (two primary + one backup), clear air, mobility
%   on, at powers where the outage is between 1e-3 and 1: analytical
%   (relay_mode_outage, incl. the weighted-SNR Stieltjes integral) and
%   Monte-Carlo (mc_relay_modes, per-realisation relay_select) must agree
%   within 4 binomial standard deviations + 2 %. Also checks the ordering
%   that holds by construction: dynamic <= max-min <= baseline, and
%   adaptive (lower threshold, Eq. 71) <= max-min.

P = default_params();
P.mob.omega2_sv = 10;
P.mob.omega2_Dv = 10;
W = weather_table('clear');
cfg = make_config('2hop_2p1b');
P.geo.D_sd = 2000;
pd = [-25 -20];
N = 3e5;
modes = {'maxmin', 'adaptive', 'weighted', 'energy', 'multiobjective', 'dynamic', 'baseline'};
mc = mc_relay_modes(cfg, W, P, pd, N, modes);
an = struct();
for k = 1:numel(modes)
    a = relay_mode_outage(modes{k}, cfg, W, P, pd);
    an.(modes{k}) = a;
    m = mc.(modes{k});
    tol = 4 * sqrt(a .* (1 - a) / N) + 0.02 * a;
    for i = 1:numel(pd)
        if a(i) > 1e-3 && abs(a(i) - m(i)) > tol(i)
            error('test_relay_modes_mc:mismatch', '%s at %g dBm: analytical %.4e, MC %.4e', ...
                  modes{k}, pd(i), a(i), m(i));
        end
    end
end
if any(an.dynamic > an.maxmin * (1 + 1e-12)) || any(an.maxmin > an.baseline * (1 + 1e-12)) ...
        || any(an.adaptive > an.maxmin * (1 + 1e-12))
    error('test_relay_modes_mc:order', 'Mode ordering dynamic <= maxmin <= baseline violated.');
end
% weighted hop CDF vs empirical CDF of the weighted SNR, single hop
hops = build_path(make_config('direct'), W, P);
pw = 10^((-20 - 30) / 10);
wF = weighted_weight(hops(1), pw);
set_seed(7);
X = fso_gain_samples(hops(1).fso, N);
Z2 = rand_gamma(hops(1).rf.m, N) / hops(1).rf.m;
s = wF * hops(1).fso.snr_1mW * (hops(1).fso.kl * X).^2 * (pw / 1e-3)^2 + ...
    (1 - wF) * rf_snr_samples(hops(1).rf, Z2, pw);
t = quantile(s, [0.05 0.3 0.7]);
Fa = weighted_hop_cdf(t, hops(1), pw);
Fe = arrayfun(@(v) mean(s <= v), t);
check_close(Fa(:).', Fe(:).', 0.03, 'weighted hop CDF vs MC');
end
