function res = mc_relay_modes(cfg, W, P, P_dBm, Nmc, modes)
%MC_RELAY_MODES  Monte-Carlo outage of the relay-selection modes vs transmit power.
%
%   res = MC_RELAY_MODES(cfg, W, P, P_dBm, Nmc, modes)
%     modes  cell array with any of 'maxmin', 'adaptive', 'weighted',
%            'energy', 'multiobjective', 'dynamic', 'baseline'
%   res.(mode)  1 x numel(P_dBm) outage, res.Nmc, res.P_dBm
%
%   Every path g / hop h gets its own FSO gain and Nakagami samples, drawn
%   once and reused for all power points (common random numbers). The path
%   is chosen per realisation with relay_select; outage = the chosen path's
%   weakest hop is below the threshold (psi_th_adapt for 'adaptive', psi_th
%   otherwise). 'dynamic' compares the relay set with an independent direct
%   S-D hybrid link and keeps the better one. Samples are processed in
%   chunks so memory stays bounded.

if nargin < 6
    modes = {'maxmin', 'adaptive', 'weighted', 'energy', 'multiobjective', 'dynamic', 'baseline'};
end
set_seed(P.sim.seed);
hops = build_path(cfg, W, P);
need_dir = any(strcmp(modes, 'dynamic'));
if need_dir
    dhop = build_path(make_config('direct'), W, P);
end
np = numel(P_dBm);
pw = 10.^((P_dBm(:).' - 30) / 10);
th = 10^(P.relay.psi_th_dB / 10);
th_a = psi_th_adapt(th, P.relay.k_adapt, P.mob.omega2_sv, P.mob.omega2_Dv, P.relay.v_ref2);
wF = zeros(cfg.M, np);
for h = 1:cfg.M
    wF(h, :) = weighted_weight(hops(h), pw);
end

cnt = zeros(numel(modes), np);
chunk = 2e5;
done = 0;
while done < Nmc
    n = min(chunk, Nmc - done);
    done = done + n;
    % per-path weakest hop: SC and weighted metrics, N x n x np
    Ssc = inf(cfg.N, n, np);
    Sw = inf(cfg.N, n, np);
    for g = 1:cfg.N
        for h = 1:cfg.M
            [pF, pR] = hop_samples(hops(h), pw, n);           % n x np
            Ssc(g, :, :) = min(Ssc(g, :, :), reshape(max(pF, pR), [1 n np]));
            pW = pF .* repmat(wF(h, :), n, 1) + pR .* repmat(1 - wF(h, :), n, 1);
            Sw(g, :, :) = min(Sw(g, :, :), reshape(pW, [1 n np]));
        end
    end
    if need_dir
        [dF, dR] = hop_samples(dhop(1), pw, n);
        Sd = max(dF, dR);                                     % n x np
    end
    for i = 1:np
        [E, D] = path_costs(cfg, P, pw(i));
        S = Ssc(:, :, i);
        for k = 1:numel(modes)
            md = modes{k};
            switch md
                case 'weighted'
                    Si = Sw(:, :, i);
                    gsel = relay_select('maxmin', Si, E, D, P, th);
                    v = Si(sub2ind(size(Si), gsel, 1:n));
                    cnt(k, i) = cnt(k, i) + sum(v < th);
                case 'baseline'
                    cnt(k, i) = cnt(k, i) + sum(S(1, :) < th);
                case 'dynamic'
                    v = max(max(S, [], 1), Sd(:, i).');
                    cnt(k, i) = cnt(k, i) + sum(v < th);
                case 'adaptive'
                    gsel = relay_select('adaptive', S, E, D, P, th_a);
                    v = S(sub2ind(size(S), gsel, 1:n));
                    cnt(k, i) = cnt(k, i) + sum(v < th_a);
                otherwise
                    gsel = relay_select(md, S, E, D, P, th);
                    v = S(sub2ind(size(S), gsel, 1:n));
                    cnt(k, i) = cnt(k, i) + sum(v < th);
            end
        end
    end
end
res.P_dBm = P_dBm;
res.Nmc = Nmc;
for k = 1:numel(modes)
    res.(modes{k}) = cnt(k, :) / Nmc;
end
end

function [pF, pR] = hop_samples(hop, pw, n)
% n x np instantaneous FSO and RF SNR samples of one hop
X = fso_gain_samples(hop.fso, n);                          % n x 1
Z2 = rand_gamma(hop.rf.m, n) / hop.rf.m;                   % n x 1
pF = (hop.fso.snr_1mW * (hop.fso.kl * X).^2) * ((pw / 1e-3).^2);
pR = rf_snr_samples(hop.rf, Z2, pw);                      % (n x 1) * (1 x np)
if hop.pLoS < 1                                            % blocked hop: FSO cut, RF NLoS
    blk = rand(n, 1) >= hop.pLoS;
    pF(blk, :) = 0;
    pR(blk, :) = rf_snr_samples(hop.rf_nlos, Z2(blk), pw);
end
end
