function test_phase_c()
%TEST_PHASE_C  Checks of the Phase C models and optimisers.
%
%   1. path_cn2 of a constant profile is that constant; HV Cn2 falls with height.
%   2. los_probability: 'none' -> 1; Al-Hourani increases with elevation.
%   3. Hybrid hop with blockage: analytical outage (hop_cdf mixture) vs
%      Monte-Carlo (mc_sweep) within 4 sigma + 2 %.
%   4. Optimisers on a small response surface: brute force over a fine
%      (H, p) grid gives the optimum to ~1e-3. WRMSPO-DRS must reach it
%      (all modes) and no method may exceed it by more than that.

% 1
v = hv_cn2(0:100:1000, 1.7e-14, 21);
if any(diff(v) > 0), error('test_phase_c:hv', 'HV profile not decreasing below 1 km.'); end
c = path_cn2(0, 0, 1.7e-14, 21);
check_close(c, hv_cn2(0, 1.7e-14, 21), 1e-3, 'path_cn2 at constant height');

% 2
P = default_params();
if los_probability(0.1, P) ~= 1, error('test_phase_c:los', 'none must give pLoS = 1.'); end
P.geo.blockage = 'alhourani';
pl = los_probability([5 20 60] * pi / 180, P);
if any(diff(pl) <= 0) || pl(end) < 0.99, error('test_phase_c:los', 'Al-Hourani LoS probability wrong.'); end

% 3
P = opt_setup(default_params());
P.geo.H_uav = 150;                         % elevation ~8.5 deg: pLoS ~0.5
cfg = make_config('2hop_1');
P.geo.D_sd = 2000;
W = weather_from_visibility(1);
pd = [-20 -10];
a = analytic_sweep(cfg, W, P, pd, struct('metrics', false));
N = 2e5;
m = mc_sweep(cfg, W, P, pd, N);
tol = 4 * sqrt(a.outage .* (1 - a.outage) / N) + 0.02 * a.outage;
if any(abs(a.outage - m.outage) > tol)
    error('test_phase_c:blockage', 'Blockage outage: analytical %s vs MC %s', mat2str(a.outage, 4), mat2str(m.outage, 4));
end

% 4
P.opt.H_grid = [100 200 400 700 1000];
P.opt.p_grid = [-10 0 10];
P.opt.n_iter = 60;
S = opt_surface(cfg, W, P);
[HH, pp] = ndgrid(linspace(100, 1000, 181), linspace(-10, 10, 81));
best = zeros(1, numel(S.modes));
for k = 1:numel(S.modes)
    best(k) = max(opt_eval(S, P, [HH(:), pp(:)], k, true));
end
tl = 2e-3;
kdrs = find(~strcmp(S.modes, 'maxmin'));
kmm = find(strcmp(S.modes, 'maxmin'));
R = opt_swarm(S, P, kdrs, true, true, 3, 2);
if R.f < max(best(kdrs)) - tl
    error('test_phase_c:opt', 'WRMSPO-DRS f = %.6f below the global optimum %.6f', R.f, max(best(kdrs)));
end
R2 = opt_swarm(S, P, kmm, true, false, 3, 2);
R3 = opt_pgd(S, P, kmm, true, 3, 2);
if R2.f > best(kmm) + tl || R3.f > best(kmm) + tl || R.f > max(best(kdrs)) + tl
    error('test_phase_c:opt', 'An optimiser exceeded the brute-force optimum.');
end
end
