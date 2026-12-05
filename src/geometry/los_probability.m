function p = los_probability(elev_rad, P)
%LOS_PROBABILITY  Probability that a ground-to-UAV hop is line-of-sight (not blocked).
%
%   p = LOS_PROBABILITY(elev_rad, P)
%   P.geo.blockage = 'none'  : p = 1 (Phase A/B, the paper's model)
%   P.geo.blockage = 'alhourani' : Al-Hourani, Kandeepan, Lardner, "Optimal LAP
%       altitude for maximum coverage", IEEE WCL 3(6), 2014:
%         p = 1 / (1 + a exp(-b (theta_deg - a)))
%       a = P.geo.los_a, b = P.geo.los_b (default: the suburban fit
%       a = 4.88, b = 0.43; urban would be a = 9.61, b = 0.16).
%   The paper itself has elevation angles (Eq. 2, 103d) but no blockage
%   model; Phase C uses this one so that the altitude has a physical
%   optimum (README "Deviations").

switch lower(P.geo.blockage)
    case 'none'
        p = ones(size(elev_rad));
    case 'alhourani'
        th = elev_rad * 180 / pi;
        p = 1 ./ (1 + P.geo.los_a * exp(-P.geo.los_b * (th - P.geo.los_a)));
    otherwise
        error('los_probability:model', 'Unknown blockage model "%s".', P.geo.blockage);
end
end
