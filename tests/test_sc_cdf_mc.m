function test_sc_cdf_mc()
%TEST_SC_CDF_MC  F_SC = F_FSO * F_RF matches the Monte-Carlo empirical CDF within 5 %.
P = default_params();
set_seed(11);
n = 1e6;
for wname = {'clear', 'rain'}
    W = weather_table(wname{1});
    F = fso_link(1000, 'sd', W, P);
    R = rf_link(1000, 'sd', W, P);
    Tab = fso_gain_table(F);
    W0 = 10^((-10 - 30) / 10);
    psiF = F.snr_1mW * (W0 / 1e-3)^2 * (F.kl * fso_gain_samples(F, n)).^2;
    psiR = rf_snr_samples(R, W0, rand_gamma(R.m, n) / R.m);
    psi = max(psiF, psiR);
    gq = sort(psi);
    gt = gq(round([0.002 0.01 0.05 0.2 0.5 0.8] * n));   % points where F is well estimated
    emp = mean(bsxfun(@le, psi, gt.'), 1).';
    ana = sc_cdf(fso_cdf(gt, F, Tab, W0), rf_cdf(gt, R, W0));
    check_close(ana, emp, 0.05, ['F_SC vs MC (' wname{1} ')']);
    % each marginal too
    empF = mean(bsxfun(@le, psiF, gt.'), 1).';
    keep = empF > 1e-3;
    check_close(fso_cdf(gt(keep), F, Tab, W0), empF(keep), 0.05, ['F_FSO vs MC (' wname{1} ')']);
end
end
