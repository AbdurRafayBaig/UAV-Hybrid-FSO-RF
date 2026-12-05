function W = weather_table(name)
%WEATHER_TABLE  One struct per weather case; it drives the FSO and RF links together.
%
%   W = WEATHER_TABLE(name) returns the case 'clear', 'dust', 'fog', 'rain',
%   'light_fog' or 'moderate_fog'. W = WEATHER_TABLE() returns all of them as
%   a struct array (the four main cases first).
%
%   Fields
%     name, label        identifiers for files and legends
%     vis_km             visibility Omega [km] (Eq. 13-16)
%     fso_table_dBkm     FSO attenuation from Table 2 [dB/km] (NaN = not in
%                        Table 2, then the visibility model of Eq. 16 is used)
%     Cn2                refractive-index structure constant [m^-2/3]
%     rf_paper_dBkm      total RF weather attenuation, Table 2 values [dB/km]
%     rain_mmh, lwc_gm3  rain rate and fog liquid-water content (ITU mode)
%     dust_rf_dBkm       dust/sand attenuation at 60 GHz [dB/km] (both modes)
%
%   Paper problems handled here (brief Sec. 6, README "Deviations"):
%   * Table 2 RF values are not physical. 'paper' mode keeps them; 'itu'
%     mode (see rf_weather_att) uses ITU-R P.676 oxygen (~15 dB/km in every
%     weather), P.838 rain and P.840 fog.
%   * Heavy fog at 170 dB/km (Table 2) is far above the visibility models
%     (Eq. 16: ~21 dB/km, Kim: ~34 dB/km at 0.5 km); the paper value is kept.

C = {
 % name           label                        vis   fso_tab  rf_paper  rain  lwc   dust
 'clear',        'Clear Air',                  50,    0.2,     0,        0,    0,    0
 'dust',         'Heavy Dust or Sand Storms',  0.5,   NaN,     6,        0,    0,    6
 'fog',          'Heavy Fog',                  0.5,   170,     15,       0,    0.5,  0
 'rain',         'Heavy Rain',                 50,    20,      1.2,      50,   0,    0
 'light_fog',    'Light Fog',                  1.0,   NaN,     1.5,      0,    0.05, 0
 'moderate_fog', 'Moderate Fog',               0.5,   NaN,     6,        0,    0.2,  0
};
% Notes on the rows:
%  dust : Table 2 gives only the visibility (0.5 km) -> FSO from Eq. 16;
%         RF 6 dB/km is the paper value, also used in 'itu' mode because
%         ITU-R has no dust recommendation.                      % ASSUMED (not in paper) for itu mode
%  light/moderate fog (Fig. 11 only): visibilities and LWC are the usual
%         Kim classes; paper-mode RF values scale 15 dB/km by LWC/0.5.    % ASSUMED (not in paper)

S = struct('name', C(:,1), 'label', C(:,2), 'vis_km', C(:,3), ...
           'fso_table_dBkm', C(:,4), 'rf_paper_dBkm', C(:,5), ...
           'rain_mmh', C(:,6), 'lwc_gm3', C(:,7), 'dust_rf_dBkm', C(:,8));
for i = 1:numel(S)
    S(i).Cn2 = 1.7e-14;          % Table 2, same in every weather (paper)
end

if nargin == 0
    W = S;
    return
end
idx = find(strcmp({S.name}, name), 1);
if isempty(idx)
    error('weather_table:unknown', 'Unknown weather case "%s".', name);
end
W = S(idx);
end
