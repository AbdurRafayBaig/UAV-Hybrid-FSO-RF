function P = opt_setup(P)
%OPT_SETUP  Model options used by the Phase C optimisation (Fig. 29).
%
%   P = OPT_SETUP(P) switches on the altitude-dependent effects that give
%   the UAV altitude a non-trivial optimum (README "Deviations"):
%     * Hufnagel-Valley Cn2(h) profile, path-weighted per hop (Eq. 51-52):
%       turbulence weakens quickly with height;
%     * Al-Hourani line-of-sight probability of the ground-to-UAV hops
%       (low elevation -> blocked: FSO cut, RF + nlos_dB);
%     * UAV and destination velocity variance P.relay.omega2_adapt
%       (Doppler, jitter and the adaptive threshold of mode 1).
%   Hover power kappa_h H^2 (Eq. 81) pushes the other way, so the
%   reliability/energy trade-off of Eq. 103 has a real optimum.

P.fso.cn2_profile = 'hv';
P.geo.blockage = 'alhourani';
P.mob.omega2_sv = P.relay.omega2_adapt;
P.mob.omega2_Dv = P.relay.omega2_adapt;
end
