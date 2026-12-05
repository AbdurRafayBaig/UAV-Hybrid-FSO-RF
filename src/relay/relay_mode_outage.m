function out = relay_mode_outage(mode, cfg, W, P, P_dBm)
%RELAY_MODE_OUTAGE  Analytical outage of a relay-selection mode (Sec. 3.5.2).
%
%   out = RELAY_MODE_OUTAGE(mode, cfg, W, P, P_dBm) returns the outage
%   probability (1 x numel(P_dBm)) of
%     'maxmin'          plain max-min selection, Eq. 89-90 at psi_th
%     'adaptive'        mode 1 (Eq. 71-74): the first path whose weakest hop
%                       reaches the mobility-adjusted threshold psi_th_adapt
%                       (Eq. 71) is used, else the max-min path. Outage is
%                       evaluated at psi_th_adapt as in Eq. 74, so it equals
%                       the max-min CDF at psi_th_adapt (velocity variances
%                       P.mob.omega2_sv / _Dv)
%     'weighted'        mode 2 (Eq. 78-80): per hop Psi_w = wF Psi_FSO +
%                       (1-wF) Psi_RF (weighted_weight), max-min over paths
%     'energy'          mode 3 (Eq. 81-83)
%     'multiobjective'  mode 4 (Eq. 84-85)
%     'dynamic'         mode 5 (Eq. 86-88): per realisation the better of
%                       the single-hop (direct S-D) path and the multi-hop
%                       relay set is used: Pout = F_direct(th) F_multihop(th)
%     'baseline'        non-adaptive reference: one fixed path, no selection
%                       (the configuration with N = 1)
%
%   Modes 3 and 4 rank paths by min-hop SNR divided by (or combined with)
%   path energy and delay. In the paper's configurations all N paths have
%   the same geometry, hence the same energy and delay, so both reduce to
%   max-min selection and their outage is Eq. 90 (see relay_select for the
%   per-realisation rules, which the Monte-Carlo uses). The paper's outage
%   expressions for the modes use 1 - [prod(1-F)]^N, a typo replaced by
%   Eq. 90 (README "Deviations").

th = 10^(P.relay.psi_th_dB / 10);
opts.metrics = false;
switch lower(mode)
    case 'adaptive'
        opts.psi_th = psi_th_adapt(th, P.relay.k_adapt, P.mob.omega2_sv, ...
                                   P.mob.omega2_Dv, P.relay.v_ref2);
        r = analytic_sweep(cfg, W, P, P_dBm, opts);
        out = r.outage;
    case {'maxmin', 'energy', 'multiobjective'}
        opts.psi_th = th;
        r = analytic_sweep(cfg, W, P, P_dBm, opts);
        out = r.outage;
    case 'baseline'
        opts.psi_th = th;
        c1 = cfg;
        c1.N = 1;
        r = analytic_sweep(c1, W, P, P_dBm, opts);
        out = r.outage;
    case 'dynamic'
        opts.psi_th = th;
        r = analytic_sweep(cfg, W, P, P_dBm, opts);
        d = analytic_sweep(make_config('direct'), W, P, P_dBm, opts);
        out = r.outage .* d.outage;
    case 'weighted'
        hops = build_path(cfg, W, P);
        pw = 10.^((P_dBm - 30) / 10);
        out = zeros(1, numel(pw));
        for i = 1:numel(pw)
            Fh = zeros(1, cfg.M);
            for h = 1:cfg.M
                Fh(h) = weighted_hop_cdf(th, hops(h), pw(i));
            end
            out(i) = eq_snr_cdf(Fh, cfg.N);
        end
    otherwise
        error('relay_mode_outage:mode', 'Unknown mode "%s".', mode);
end
end
