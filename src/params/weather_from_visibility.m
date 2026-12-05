function W = weather_from_visibility(vis_km)
%WEATHER_FROM_VISIBILITY  Fog weather case for a given visibility Omega [km] (Fig. 29a).
%
%   FSO: attenuation from the visibility model of Eq. 16.
%   RF : fog liquid-water content from Eldridge's relation
%        Omega = 0.024 * LWC^(-0.65) km  ->  LWC = (0.024/Omega)^(1/0.65) g/m^3,
%        paper-mode attenuation 15 dB/km * LWC/0.5 (the same scaling used for
%        light/moderate fog in weather_table), ITU mode uses P.840 with this LWC.
%   Cn2 at ground level as in Table 2.                    % ASSUMED (not in paper)

W = weather_table('fog');
W.name = sprintf('vis_%gkm', vis_km);
W.label = ['Fog, Omega = ' num2str(vis_km) ' km'];
W.vis_km = vis_km;
W.fso_table_dBkm = NaN;
W.lwc_gm3 = (0.024 / vis_km)^(1 / 0.65);
W.rf_paper_dBkm = 15 * W.lwc_gm3 / 0.5;
end
