function c = hv_cn2(h, A, v_wind)
%HV_CN2  Hufnagel-Valley refractive-index structure profile Cn2(h) [m^-2/3] (Eq. 51-52).
%
%   c = HV_CN2(h, A, v_wind)
%     h       height above ground [m] (any shape)
%     A       ground-level value [m^-2/3] (the weather's Cn2, Table 2: 1.7e-14)
%     v_wind  rms high-altitude wind speed [m/s] (21 m/s gives HV-5/7)
%   Cn2(h) = 0.00594 (v/27)^2 (1e-5 h)^10 exp(-h/1000)
%            + 2.7e-16 exp(-h/1500) + A exp(-h/100)

h = max(h, 0);
c = 0.00594 * (v_wind / 27)^2 * (1e-5 * h).^10 .* exp(-h / 1000) ...
    + 2.7e-16 * exp(-h / 1500) + A * exp(-h / 100);
end
