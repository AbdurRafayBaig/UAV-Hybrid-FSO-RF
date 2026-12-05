function hops = build_path(cfg, W, P)
%BUILD_PATH  FSO and RF models of every hop of one path of a configuration.
%
%   hops = BUILD_PATH(cfg, W, P) returns a 1 x M struct array with fields
%     fso  (fso_link), tab (fso_gain_table), rf (rf_link), L, type,
%     pLoS (los_probability) and rf_nlos (RF link with the extra NLoS loss).
%   The geometry comes from uav_geometry with P.geo.D_sd, P.geo.H_uav and
%   P.geo.Hs. Hops with the same length and type share one gain table.

G = uav_geometry(P.geo.D_sd, cfg.M, P.geo.H_uav, P.geo.Hs, cfg.via_uav);
hops = struct('L', {}, 'type', {}, 'fso', {}, 'tab', {}, 'rf', {}, 'pLoS', {}, 'rf_nlos', {});
for h = 1:cfg.M
    hops(h).L = G.L(h);
    hops(h).type = G.type{h};
    hops(h).fso = fso_link(G.L(h), G.type{h}, W, P);
    hops(h).rf = rf_link(G.L(h), G.type{h}, W, P);
    % blockage of ground-to-air hops (Phase C option, los_probability)
    switch G.type{h}
        case 'rr',     el = pi / 2;                                   % air-to-air: never blocked
        case 'sd_uav', el = atan2(P.geo.H_uav, P.geo.D_sd / 2);       % UAV midway
        otherwise,    el = G.elev(h);
    end
    hops(h).pLoS = los_probability(el, P);
    hops(h).rf_nlos = hops(h).rf;
    hops(h).rf_nlos.snr_per_W = hops(h).rf.snr_per_W * 10^(-P.geo.nlos_dB / 10);
    reuse = 0;
    for j = 1:h-1
        if abs(hops(j).L - G.L(h)) < 1e-9 && strcmp(hops(j).type, G.type{h})
            reuse = j;
            break
        end
    end
    if reuse
        hops(h).tab = hops(reuse).tab;
    else
        hops(h).tab = fso_gain_table(hops(h).fso);
    end
end
end
