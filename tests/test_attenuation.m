function test_attenuation()
%TEST_ATTENUATION  Omega = 0.5 km at 1550 nm: ~21 dB/km with Eq. 16, ~34 dB/km with Kim.
a16 = visibility_attenuation(0.5, 1550e-9, 'eq16');
akim = visibility_attenuation(0.5, 1550e-9, 'kim');
assert(abs(a16 - 21) < 1, sprintf('Eq. 16 gives %.2f dB/km, expected ~21', a16));
assert(abs(akim - 34) < 1, sprintf('Kim gives %.2f dB/km, expected ~34', akim));
% clear air (50 km): both ~0.2 dB/km order of magnitude, p = 1.3
aclr = visibility_attenuation(50, 1550e-9, 'eq16');
assert(aclr > 0.05 && aclr < 0.5, sprintf('clear-air attenuation %.3f dB/km', aclr));
% Beer-Lambert in fso_link: 170 dB/km over 1 km -> 170 dB loss
P = default_params();
F = fso_link(1000, 'sd', weather_table('fog'), P);
check_close(F.loss_dB, 170, 1e-12, 'heavy-fog loss');
check_close(20 * log10(F.kl), -170, 1e-9, 'k_l in dB');
end
