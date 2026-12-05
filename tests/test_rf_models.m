function test_rf_models()
%TEST_RF_MODELS  ITU attenuation values, Nakagami sampler/CDF, Doppler penalty.
% ITU-R values at 60 GHz
A = itu_attenuation(weather_table('rain'), 60e9);
check_close(A.rain, 17.2, 0.01, 'P.838 rain 50 mm/h');
check_close(A.oxy, 15, 1e-12, 'P.676 oxygen');
Af = itu_attenuation(weather_table('fog'), 60e9);
% P.840 at 60 GHz, 0 C: K_l ~ 2.5 (dB/km)/(g/m^3) -> ~1.2 dB/km at 0.5 g/m^3
assert(Af.fog > 1.0 && Af.fog < 1.5, sprintf('P.840 fog %.2f dB/km, expected ~1.2', Af.fog));

% free-space path loss at 60 GHz, 1 km
P = default_params();
R = rf_link(1000, 'sd', weather_table('clear'), P);
check_close(R.fspl_dB, 128.0, 1e-3, 'FSPL 60 GHz 1 km');

% Nakagami samples vs CDF (with Doppler)
set_seed(8);
P.mob.omega2_sv = 30; P.mob.omega2_Dv = 10;
R = rf_link(1000, 'rd', weather_table('clear'), P);
assert(R.S < 1 && R.S > 0.9, 'Doppler factor out of range');
n = 1e6; Wm = 1e-5;
psi = rf_snr_samples(R, Wm, rand_gamma(R.m, n) / R.m);
q = sort(psi);
gt = q(round([0.01 0.1 0.5 0.9] * n));
emp = mean(bsxfun(@le, psi, gt.'), 1).';
check_close(rf_cdf(gt, R, Wm), emp, 0.03, 'Nakagami + Doppler CDF vs MC');
assert(max(psi) < R.S / (1 - R.S), 'ICI cap violated');

% Doppler: no motion -> S = 1; small CFO -> 1 - pi^2 sigma^2 / 3
assert(doppler_sicf(0) == 1);
check_close(1 - doppler_sicf(0.01), pi^2 * 1e-4 / 3, 0.01, 'Taylor form of Eq. 70');

% Gamma sampler moments
for a = [0.5 2 5]
    x = rand_gamma(a, 1e6);
    check_close([mean(x) var(x)], [a a], 0.02, sprintf('rand_gamma(%g)', a));
end
end
