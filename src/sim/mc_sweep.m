function res = mc_sweep(cfg, W, P, P_dBm, Nmc)
%MC_SWEEP  Monte-Carlo outage, BER, capacity and mean SNR vs transmit power.
%
%   res = MC_SWEEP(cfg, W, P, P_dBm, Nmc)
%   For every path g and hop h, Nmc channel samples are drawn once
%   (FSO gain k_t k_e k_a, RF Nakagami power) and reused for all power
%   points (common random numbers). Then
%       Psi_SC(g,h) = max(Psi_FSO, Psi_RF)                 (Eq. 67)
%       Psi_eq      = max_g min_h Psi_SC(g,h)               (Eq. 89)
%   and the metrics are sample means: outage = mean(Psi_eq < psi_th),
%   BER = mean(Pe(Psi_eq)), capacity = mean(log2(1 + Psi_eq)).
%   Samples are processed path by path, so memory is O(np * Nmc).
%
%   res fields: P_dBm, outage, ber (nmod x np), cap, mean_snr, Nmc.

if nargin < 5, Nmc = P.sim.N_mc; end
set_seed(P.sim.seed);
hops = build_path(cfg, W, P);
np = numel(P_dBm);
pw = 10.^((P_dBm(:) - 30) / 10);           % np x 1 [W]
th = 10^(P.relay.psi_th_dB / 10);

best = zeros(np, Nmc);                     % running max over paths
for gidx = 1:cfg.N
    pmin = inf(np, Nmc);                   % running min over hops
    for h = 1:cfg.M
        F = hops(h).fso;
        R = hops(h).rf;
        X = fso_gain_samples(F, Nmc).';                 % 1 x Nmc
        Z2 = rand_gamma(R.m, Nmc).' / R.m;              % 1 x Nmc
        psiF = (F.snr_1mW * (F.kl * X).^2) .* ((pw / 1e-3).^2);   % np x Nmc
        psiR = rf_snr_samples(R, pw, Z2);                         % np x Nmc
        if hops(h).pLoS < 1                                       % blocked hop: FSO cut, RF NLoS
            blk = rand(1, Nmc) >= hops(h).pLoS;
            psiF(:, blk) = 0;
            psiR(:, blk) = rf_snr_samples(hops(h).rf_nlos, pw, Z2(blk));
        end
        pmin = min(pmin, max(psiF, psiR));
    end
    best = max(best, pmin);
end

res.P_dBm = P_dBm;
res.Nmc = Nmc;
res.mods = P.mod.list;
res.outage = mean(best < th, 2).';
res.ber = zeros(numel(P.mod.list), np);
for k = 1:numel(P.mod.list)
    res.ber(k, :) = mean(ber_mod(best, P.mod.list{k}, P.mod.ber_form), 2).';
end
res.cap = mean(log2(1 + best), 2).';
res.mean_snr = mean(best, 2).';
end
