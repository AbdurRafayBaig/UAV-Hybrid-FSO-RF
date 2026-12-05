function Fw = weighted_hop_cdf(t, hop, pw)
%WEIGHTED_HOP_CDF  CDF of the weighted hop SNR Psi_w = a Psi_FSO + b Psi_RF (mode 2).
%
%   Fw = WEIGHTED_HOP_CDF(t, hop, pw)
%     t    SNR values (linear), vector
%     hop  one element of build_path
%     pw   transmit power per link [W], scalar
%
%   With a = wF, b = 1 - wF (weighted_weight) and independent links,
%       P(a X + b Y <= t) = int_0^{t/b} F_X((t - b y)/a) dF_Y(y).
%   The Stieltjes integral is evaluated on a grid in y that is geometric
%   near 0 (where F_Y ~ y^m) and uses exact CDF increments of Y, so no
%   density is needed and the deep tail keeps its relative accuracy.

a = weighted_weight(hop, pw);
b = 1 - a;
t = t(:);
if b < 1e-12
    Fw = fso_cdf(t / a, hop.fso, hop.tab, pw);
elseif a < 1e-12
    Fw = rf_cdf(t / b, hop.rf, pw);
else
    Fw = stieltjes(t, a, b, hop, pw);
end
% blocked hop (pLoS < 1, Phase C option): Psi_FSO = 0, RF with NLoS loss
if hop.pLoS < 1
    if b < 1e-12
        Fn = ones(size(t));
    else
        Fn = rf_cdf(t / b, hop.rf_nlos, pw);
    end
    Fw = hop.pLoS * Fw + (1 - hop.pLoS) * Fn;
end
end

function Fw = stieltjes(t, a, b, hop, pw)
u = [0, logspace(-10, 0, 800)];               % fraction of t/b
Fw = zeros(size(t));
for i = 1:numel(t)
    y = u * t(i) / b;
    FY = rf_cdf(y, hop.rf, pw);
    dFY = diff(FY);
    ym = 0.5 * (y(1:end-1) + y(2:end));
    FX = fso_cdf(max(t(i) - b * ym, 0) / a, hop.fso, hop.tab, pw);
    Fw(i) = sum(dFY .* FX);
end
Fw = min(max(Fw, 0), 1);
end
