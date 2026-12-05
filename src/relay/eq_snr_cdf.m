function Feq = eq_snr_cdf(Fh, N)
%EQ_SNR_CDF  CDF of the max-min equivalent SNR of N parallel M-hop DF paths (Eq. 89-90).
%
%   Feq = EQ_SNR_CDF(Fh, N)
%     Fh  ng x M matrix: hybrid (SC) CDF of each hop of one path, evaluated
%         on ng SNR points. The N paths are statistically identical (same
%         geometry and weather), as in every configuration of the paper.
%         Fh may also be ng x M x N for non-identical paths (then N is
%         ignored).
%
%   Psi_eq = max_g min_h Psi_SC(g,h). Path g is in outage when ANY hop is:
%       q_g = 1 - prod_h (1 - F_gh),    Feq = prod_g q_g          (Eq. 90)
%   NOTE: Eq. 74, 80, 83, 85 and 88 of the paper write 1 - [prod_h(1-F)]^N,
%   which is the probability that some link fails and grows with N. It is a
%   typo; Eq. 90 is the correct max-min CDF (README "Deviations").
%
%   q_g is computed as -expm1(sum(log1p(-F))) so that values down to the
%   double-precision limit (outage of 1e-40 and below) keep full accuracy.

Fh = min(max(Fh, 0), 1);
lq = log(-expm1(sum(log1p(-Fh), 2)));          % ng x 1 x Npaths : log q_g
if size(Fh, 3) > 1
    Feq = exp(sum(lq, 3));
else
    Feq = exp(N * lq);
end
end
