function res = analytic_sweep(cfg, W, P, P_dBm, opts)
%ANALYTIC_SWEEP  Analytical outage, BER, capacity, mean SNR and EE vs transmit power.
%
%   res = ANALYTIC_SWEEP(cfg, W, P, P_dBm)
%   res = ANALYTIC_SWEEP(cfg, W, P, P_dBm, opts)
%     cfg    configuration (make_config)
%     W      weather (weather_table)
%     P      parameters (default_params)
%     P_dBm  transmit powers [dBm]; each transmitter sends this power on
%            both the FSO (W0) and the RF (Wm) link.
%     opts.metrics  false to compute the outage only (faster)
%     opts.psi_th   outage threshold(s), linear (default P.relay.psi_th_dB)
%
%   Per hop: F_SC = F_FSO * F_RF (Eq. 68, hop_cdf, incl. optional blockage);
%   path/relay: Eq. 90.
%   Outage = F_eq(psi_th) (Eq. 90); BER/capacity via cdf_metrics.
%
%   res fields: P_dBm, outage (nth x np), ber (nmod x np), cap, mean_snr, ee,
%   mods, hops.

if nargin < 5, opts = struct(); end
if ~isfield(opts, 'metrics'), opts.metrics = true; end
if ~isfield(opts, 'psi_th'), opts.psi_th = 10^(P.relay.psi_th_dB / 10); end

hops = build_path(cfg, W, P);
M = cfg.M;
np = numel(P_dBm);
pw = 10.^((P_dBm - 30) / 10);              % [W]
th = opts.psi_th(:);

res.P_dBm = P_dBm;
res.mods = P.mod.list;
res.hops = hops;
res.outage = zeros(numel(th), np);

if opts.metrics
    g = logspace(log10(P.sim.gamma_min), log10(P.sim.gamma_max), P.sim.n_gamma).';
    res.ber = zeros(numel(P.mod.list), np);
    res.cap = zeros(1, np);
    res.mean_snr = zeros(1, np);
end

for i = 1:np
    % outage at the threshold(s)
    Fh = zeros(numel(th), M);
    for h = 1:M
        Fh(:, h) = hop_cdf(th, hops(h), pw(i));
    end
    res.outage(:, i) = eq_snr_cdf(Fh, cfg.N);

    if opts.metrics
        Fg = zeros(numel(g), M);
        for h = 1:M
            Fg(:, h) = hop_cdf(g, hops(h), pw(i));
        end
        Feq = eq_snr_cdf(Fg, cfg.N);
        mt = cdf_metrics(g, Feq, P.mod.list, P.mod.ber_form);
        res.ber(:, i) = mt.ber;
        res.cap(i) = mt.cap;
        res.mean_snr(i) = mt.mean_snr;
    end
end
if opts.metrics
    res.ee = energy_eff(res.cap, cfg, P, pw);
end
end
