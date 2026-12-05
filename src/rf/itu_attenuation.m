function A = itu_attenuation(W, fc)
%ITU_ATTENUATION  ITU-R based specific attenuation at the RF carrier [dB/km].
%
%   A = ITU_ATTENUATION(W, fc) returns a struct with fields oxy, rain, fog,
%   dust and total for weather struct W at carrier fc [Hz].
%
%   oxy  : ITU-R P.676 sea-level oxygen absorption. Around 60 GHz the O2
%          complex gives ~15 dB/km (it is this value that Table 2 calls
%          "15 dB/km (fog)"). It applies in every weather, clear air too.
%   rain : ITU-R P.838-3, gamma = k R^alpha, horizontal polarisation,
%          k = 0.8606, alpha = 0.7656 at 60 GHz -> ~17.2 dB/km at 50 mm/h.
%   fog  : ITU-R P.840 Rayleigh model, gamma = K_l(f, T) * LWC, double-Debye
%          permittivity of water at T = 273.15 K -> ~1.2 dB/km at 0.5 g/m^3.
%   dust : no ITU-R recommendation; Table 2 value kept.
%
%   Only fc = 60 GHz is tabulated for P.676/P.838 (the paper's carrier).

if abs(fc - 60e9) > 1e6
    error('itu_attenuation:freq', 'ITU coefficients are tabulated for 60 GHz only.');
end
f = fc / 1e9;

A.oxy = 15.0;                                   % P.676, 60 GHz, sea level

kH = 0.8606; aH = 0.7656;                       % P.838-3 at 60 GHz
A.rain = kH * W.rain_mmh^aH;

% P.840: K_l in (dB/km)/(g/m^3)
T = 273.15;
th = 300 / T;
e0 = 77.66 + 103.3 * (th - 1);
e1 = 0.0671 * e0;
e2 = 3.52;
fp = 20.20 - 146 * (th - 1) + 316 * (th - 1)^2;
fs = 39.8 * fp;
epp = f * (e0 - e1) / (fp * (1 + (f / fp)^2)) + f * (e1 - e2) / (fs * (1 + (f / fs)^2));
ep  = (e0 - e1) / (1 + (f / fp)^2) + (e1 - e2) / (1 + (f / fs)^2) + e2;
eta = (2 + ep) / epp;
Kl = 0.819 * f / (epp * (1 + eta^2));
A.fog = Kl * W.lwc_gm3;

A.dust = W.dust_rf_dBkm;
A.total = A.oxy + A.rain + A.fog + A.dust;
end
