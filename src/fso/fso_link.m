function F = fso_link(L, type, W, P)
%FSO_LINK  All FSO parameters of one hop (Eq. 8-31).
%
%   F = FSO_LINK(L, type, W, P)
%     L     hop length [m]
%     type  'sd', 'sd_uav', 'sr', 'rr' or 'rd' (from uav_geometry)
%     W     weather struct (weather_table)
%     P     parameter struct (default_params)
%
%   Combined channel k = k_l * k_t * k_e * k_a (Eq. 31):
%     k_l  Beer-Lambert, exp(-gamma*L) (Eq. 12), gamma from Table 2 or Eq. 16
%     k_t  turbulence (GG or EW, unit mean)
%     k_e  pointing error, A0 exp(-2r^2/w_zeq^2), r ~ Rayleigh(sigma_s)
%     k_a  angle-of-arrival: Eq. 30 has two point masses, k_a = 0 with
%          probability exp(-fov^2/(2 sigma_a^2)) (AoA outside the FOV),
%          k_a = 1 otherwise.
%   SNR (Eq. 8): Psi = Psi_1mW * (W0/1 mW)^2 * k^2.
%
%   Jitter variance with UAV mobility (Eq. 22-23):
%     sr     : sigma_pe^2 + omega_sv^2 tau^2/4
%     rd     : sigma_pe^2 + L^2 sigma_theta^2 + omega_Dv^2 tau^2/4
%     rr     : sigma_pe^2 + 2 omega_sv^2 tau^2/4   (both ends move; extension)
%     sd_uav : sigma_pe^2 + (omega_sv^2 + omega_Dv^2) tau^2/4
%     sd     : sigma_pe^2 + omega_Dv^2 tau^2/4     (no UAV on the link)
%   Eq. 24 combines two orthogonal components as ((s_g^6 + s_h^6)/2)^(1/3);
%   with isotropic jitter (s_g = s_h) this equals s^2, so it is implicit here.

F.L = L;
F.type = type;

% ---- attenuation k_l
switch lower(P.fso.att_model)
    case 'table'
        if isnan(W.fso_table_dBkm)
            att = visibility_attenuation(W.vis_km, P.fso.lambda, 'eq16');
        else
            att = W.fso_table_dBkm;
        end
    case {'eq16', 'kim'}
        att = visibility_attenuation(W.vis_km, P.fso.lambda, P.fso.att_model);
    otherwise
        error('fso_link:att_model', 'Unknown att_model "%s".', P.fso.att_model);
end
F.att_dBkm = att;
F.loss_dB = att * L / 1000;                    % attenuation loss on this hop
F.kl = 10^(-F.loss_dB / 20);                   % amplitude coefficient k_l

% ---- turbulence k_t
%      'const' (default): Cn2 = W.Cn2 on every hop (Table 2)
%      'hv'            : Hufnagel-Valley profile with ground value W.Cn2,
%                        path-weighted over the hop's end heights (Eq. 51-52)
switch lower(P.fso.cn2_profile)
    case 'const'
        cn2 = W.Cn2;
    case 'hv'
        H = P.geo.H_uav;
        switch type
            case 'sr',             hh = [P.geo.Hs, H];
            case 'rr',             hh = [H, H];
            case 'rd',             hh = [H, 0];
            case {'sd', 'sd_uav'}, hh = [P.geo.Hs, 0];
        end
        cn2 = path_cn2(hh(1), hh(2), W.Cn2, P.fso.v_wind);
    otherwise
        error('fso_link:cn2_profile', 'Unknown cn2_profile "%s".', P.fso.cn2_profile);
end
F.Cn2 = cn2;
F.turb = turb_params(cn2, P.fso.lambda, L, P.fso.turb_model);

% ---- pointing error k_e with mobility jitter
t4 = P.mob.tau^2 / 4;
s2 = P.fso.sigma_pe^2;
switch type
    case 'sr',     s2 = s2 + P.mob.omega2_sv * t4;
    case 'rd',     s2 = s2 + (L * P.fso.sigma_theta)^2 + P.mob.omega2_Dv * t4;
    case 'rr',     s2 = s2 + 2 * P.mob.omega2_sv * t4;
    case 'sd_uav', s2 = s2 + (P.mob.omega2_sv + P.mob.omega2_Dv) * t4;
    case 'sd',     s2 = s2 + P.mob.omega2_Dv * t4;
    otherwise
        error('fso_link:type', 'Unknown link type "%s".', type);
end
w_z = sqrt(P.fso.w0^2 + (P.fso.theta_div * L)^2);
F.w_z = w_z;
F.pe = pointing_params(P.fso.D_rx, w_z, sqrt(s2));

% ---- angle of arrival k_a
F.p_aoa = exp(-P.fso.fov^2 / (2 * P.fso.sigma_aoa^2));   % P(k_a = 0)

% ---- SNR scale (Eq. 8), linear, for W0 = 1 mW and k = 1
F.snr_1mW = 10^(P.fso.snr_1mW_dB / 10);
end
