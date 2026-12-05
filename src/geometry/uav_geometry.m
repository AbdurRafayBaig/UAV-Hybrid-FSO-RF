function G = uav_geometry(D_sd, M, H_uav, Hs, via_uav)
%UAV_GEOMETRY  Hop lengths, link types and elevation angles of one relay path.
%
%   G = UAV_GEOMETRY(D_sd, M, H_uav, Hs, via_uav)
%     D_sd    ground distance source -> destination [m]
%     M       number of hops (links) on the path
%     H_uav   UAV altitude [m]
%     Hs      source height [m]
%     via_uav for M = 1: true if the single hop goes through a UAV relay
%             (Eq. 86, "one hop with N UAV relays"), false for the direct link
%
%   The path is split into M equal horizontal segments d = D_sd/M.
%     hop 1      S -> R1 : L_sr = sqrt((Hs - H_uav)^2 + d^2)   (Eq. 1)
%     hops 2..M-1 R -> R  : L    = d (UAVs at the same altitude)
%     hop M      RM -> D : L_rd = sqrt(H_uav^2 + d^2)          (Eq. 1)
%   For M = 1 the hop is the line S-D of length D_sd (Eq. 86 treats the
%   one-hop relay path as a single link).
%
%   Output struct G
%     L      1xM hop lengths [m]
%     type   1xM cell: 'sd' (direct), 'sd_uav', 'sr', 'rr', 'rd'
%     elev   1xM elevation angle of each hop [rad] (Eq. 2 without the
%            weather correction term, which the paper does not quantify)

if nargin < 5, via_uav = false; end
validateattributes(M, {'numeric'}, {'scalar', 'integer', 'positive'});

d = D_sd / M;
L = zeros(1, M);
elev = zeros(1, M);
type = cell(1, M);

if M == 1
    L(1) = D_sd;
    elev(1) = atan2(abs(Hs - 0), D_sd);
    if via_uav, type{1} = 'sd_uav'; else, type{1} = 'sd'; end
else
    for h = 1:M
        if h == 1
            L(h) = sqrt((Hs - H_uav)^2 + d^2);
            elev(h) = atan2(abs(H_uav - Hs), d);
            type{h} = 'sr';
        elseif h == M
            L(h) = sqrt(H_uav^2 + d^2);
            elev(h) = atan2(H_uav, d);
            type{h} = 'rd';
        else
            L(h) = d;
            elev(h) = 0;
            type{h} = 'rr';
        end
    end
end

G.L = L;
G.type = type;
G.elev = elev;
end
