function test_turbulence()
%TEST_TURBULENCE  GG / EW samplers and pdfs: unit mean, scintillation index, normalisation.
set_seed(3);
n = 2e6;
for L = [300 1000 3000]
    T = turb_params(1.7e-14, 1550e-9, L, 'GG');
    x = turb_samples(T, n);
    check_close(mean(x), 1, 0.01, sprintf('GG mean (L=%g)', L));
    check_close(var(x), T.SI, 0.05, sprintf('GG variance (L=%g)', L));
    % pdf area on a log grid (u = log t): int f(t) t du; reaches 1e-60 because
    % the EW pdf is integrably singular at 0 in weak turbulence
    u = linspace(log(1e-60), log(1e2), 60001);
    t = exp(u);
    area = @(TT) trapz(u, exp(turb_logpdf(t, TT) + u));
    check_close(area(T), 1, 2e-3, sprintf('GG pdf area (L=%g)', L));

    E = turb_params(1.7e-14, 1550e-9, L, 'EW');
    y = turb_samples(E, n);
    check_close(mean(y), 1, 0.01, sprintf('EW mean (L=%g)', L));
    check_close(area(E), 1, 2e-3, sprintf('EW pdf area (L=%g)', L));
    % EW fit reproduces the scintillation index to within the fit accuracy
    check_close(var(y), E.SI, 0.25, sprintf('EW scintillation index (L=%g)', L));
end
% Rytov variance of the default 1 km link (hand calculation 0.337)
T = turb_params(1.7e-14, 1550e-9, 1000, 'GG');
check_close(T.sigR2, 0.337, 0.01, 'Rytov variance');
end
