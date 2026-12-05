function R = rf_link(L, type, W, P)
%RF_LINK  All RF (60 GHz, Nakagami-m) parameters of one hop (Eq. 58-66, 69-70).
%
%   R = RF_LINK(L, type, W, P)
%
%   Path gain (Eq. 62/65), in dB:
%     Gp = Gt + Gr - 20 log10(4 pi L / lambda) - (L/1 km) * gamma_w - misc_loss
%   gamma_w is Table 2 ('paper' mode) or ITU-R ('itu' mode, itu_attenuation).
%   Average SNR (Eq. 59): Psi_bar = Wm * 10^(Gp/10) / sigma_m^2.
%   Instantaneous SNR: Psi = Psi_bar * z^2 with z^2 ~ Gamma(m, 1/m) (Eq. 61).
%
%   Doppler (Eq. 69-70): normalised CFO eps = fc v / (c * df) with the
%   relative speed v ~ N(0, sigma_v^2). The useful-signal factor is
%   S = E[sinc^2(eps)] and the inter-carrier interference is 1 - S, so
%       Psi_eff = Psi S / (1 + Psi (1 - S)).
%   sigma_v^2 by link type: sr omega_sv^2, rr 2 omega_sv^2,
%   rd / sd_uav omega_sv^2 + omega_Dv^2, sd omega_Dv^2.

c0 = 299792458;
lambda = c0 / P.rf.fc;
switch lower(P.rf.att_mode)
    case 'paper'
        att = W.rf_paper_dBkm;
    case 'itu'
        A = itu_attenuation(W, P.rf.fc);
        att = A.total;
    otherwise
        error('rf_link:att_mode', 'Unknown att_mode "%s".', P.rf.att_mode);
end
R.L = L;
R.type = type;
R.m = P.rf.m;
R.att_dBkm = att;
R.fspl_dB = 20 * log10(4 * pi * L / lambda);
R.weather_loss_dB = att * L / 1000;
R.Gp_dB = P.rf.Gt_dBi + P.rf.Gr_dBi - R.fspl_dB - R.weather_loss_dB - P.rf.misc_loss_dB;
noise_W = 10^((P.rf.noise_dBm - 30) / 10);
R.snr_per_W = 10^(R.Gp_dB / 10) / noise_W;

switch type
    case 'sr',               sv2 = P.mob.omega2_sv;
    case 'rr',               sv2 = 2 * P.mob.omega2_sv;
    case {'rd', 'sd_uav'},   sv2 = P.mob.omega2_sv + P.mob.omega2_Dv;
    case 'sd',               sv2 = P.mob.omega2_Dv;
    otherwise
        error('rf_link:type', 'Unknown link type "%s".', type);
end
R.sigma_eps = P.rf.fc * sqrt(sv2) / (c0 * P.rf.subcarrier_Hz);
R.S = doppler_sicf(R.sigma_eps);
end
