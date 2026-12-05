function test_eq90_tail()
%TEST_EQ90_TAIL  Eq. 90 keeps full accuracy for very small link CDFs (deep outage).
Fh = [1e-15 2e-15 3e-15];                   % three hops
q = 6e-15 - (2e-30 + 3e-30 + 6e-30) + 6e-45;    % exact 1 - prod(1 - F)
check_close(eq_snr_cdf(Fh, 1), q, 1e-9, 'single path');
check_close(eq_snr_cdf(Fh, 2), q^2, 1e-9, 'two paths');
check_close(eq_snr_cdf(Fh, 4), q^4, 1e-9, 'four paths (~1e-57)');
% non-identical paths (3-D input)
F3 = cat(3, [0.1 0.2], [0.3 0.05]);
check_close(eq_snr_cdf(F3), (1 - 0.9 * 0.8) * (1 - 0.7 * 0.95), 1e-12, 'non-identical paths');
% limits
assert(eq_snr_cdf([0 0], 3) == 0 && eq_snr_cdf([1 0.5], 2) == 1);
% geometry sanity (Eq. 1): S-R and R-D slant ranges
G = uav_geometry(3000, 3, 400, 0, true);
check_close(G.L, [hypot(400, 1000) 1000 hypot(400, 1000)], 1e-12, 'Eq. 1 hop lengths');
end
