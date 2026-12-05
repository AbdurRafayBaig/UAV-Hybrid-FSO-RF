function c = path_cn2(h1, h2, A, v_wind)
%PATH_CN2  Path-weighted Cn2 of a slant FSO hop from height h1 (Tx) to h2 (Rx).
%
%   For a plane wave the Rytov variance of a path with varying Cn2 is
%       sigma_R^2 = 2.25 k^(7/6) int_0^L Cn2(z) (1 - z/L)^(5/6) z-weighting dz
%   (Andrews & Phillips), which equals 1.23 Cn2_eff k^(7/6) L^(11/6) with
%       Cn2_eff = (11/6) int_0^1 Cn2(h(u)) (1 - u)^(5/6) du,
%   u = z/L measured from the transmitter, h(u) = h1 + (h2 - h1) u.
%   A constant profile returns Cn2_eff = Cn2. Used with P.fso.cn2_profile = 'hv'.

n = 400;
u = ((1:n) - 0.5) / n;                  % midpoint rule
w = (11/6) * (1 - u).^(5/6) / n;
c = sum(w .* hv_cn2(h1 + (h2 - h1) * u, A, v_wind));
end
