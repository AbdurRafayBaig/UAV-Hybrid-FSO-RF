function test_fso_cdf_mc()
%TEST_FSO_CDF_MC  Analytical FSO CDF (turbulence x pointing x AoA) vs Monte-Carlo, GG and EW.
P = default_params();
P.fso.sigma_aoa = 4e-3;            % larger AoA outage so the atom is visible
set_seed(5);
n = 1e6;
for model = {'GG', 'EW'}
    for sig = [0.2 0.5]
        P.fso.turb_model = model{1};
        P.fso.sigma_pe = sig;
        F = fso_link(1000, 'sr', weather_table('clear'), P);
        Tab = fso_gain_table(F);
        X = fso_gain_samples(F, n);
        W0 = 1e-3;
        psi = F.snr_1mW * (F.kl * X).^2;
        q = sort(psi);
        gt = q(round([0.01 0.05 0.25 0.5 0.75 0.95] * n));
        emp = mean(bsxfun(@le, psi, gt.'), 1).';
        ana = fso_cdf(gt, F, Tab, W0);
        check_close(ana, emp, 0.04, sprintf('F_FSO %s sigma=%.1f', model{1}, sig));
        % AoA atom: P(Psi = 0) = p_aoa
        check_close(fso_cdf(0, F, Tab, W0), F.p_aoa, 1e-12, 'AoA atom');
    end
end
% lower tail follows the power law z^min(beta, xi^2) (diversity order, Eq. 50)
% (sigma_pe = 0.8 m gives xi^2 ~ 2.4, well below beta ~ 6.2, so the slope is xi^2)
P.fso.turb_model = 'GG'; P.fso.sigma_pe = 0.8; P.fso.sigma_aoa = 1e-6;
F = fso_link(1000, 'sr', weather_table('clear'), P);
Tab = fso_gain_table(F);
z = [1e-20 1e-18];
lg = interp1(Tab.logz, Tab.logG, log(z));
slope = diff(lg) / diff(log(z));
check_close(slope, min([F.turb.alpha, F.turb.beta, F.pe.xi^2]), 0.02, 'tail slope');
end
