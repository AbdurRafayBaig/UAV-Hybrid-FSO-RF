function out = cdf_metrics(g, F, mods, form)
%CDF_METRICS  Average BER, ergodic capacity and mean SNR from an SNR CDF.
%
%   out = CDF_METRICS(g, F, mods, form)
%     g     column vector of SNR points (linear, increasing, log-spaced)
%     F     CDF at g (same size). F may have several columns (one per
%           power point); outputs then have one entry per column.
%     mods  cell array of modulation names (see ber_mod)
%     form  'paper' or 'standard' BER formulas
%
%   Exact identities (integration by parts, Pe decreasing, Pe(inf) = 0):
%     average BER   E[Pe(Psi)] = int_0^inf (-Pe'(g)) F(g) dg            (Eq. 98/100)
%     capacity      E[log2(1+Psi)] = 1/ln2 int_0^inf (1-F(g))/(1+g) dg  (Eq. 93)
%     mean SNR      E[Psi] = int_0^inf (1 - F(g)) dg
%   The piece [0, g(1)] is added with F ~ F(g(1)) there. These forms keep
%   full accuracy for BER values far below what Monte-Carlo can reach.
%
%   out.ber   numel(mods) x ncol, out.cap 1 x ncol [b/s/Hz], out.mean_snr 1 x ncol

g = g(:);
ncol = size(F, 2);
g1 = g(1);
out.ber = zeros(numel(mods), ncol);
for k = 1:numel(mods)
    [Pe, dPe, Pe0] = ber_mod(g, mods{k}, form);
    Pe1 = Pe(1);
    for c = 1:ncol
        out.ber(k, c) = trapz(g, dPe .* F(:, c)) + F(1, c) * (Pe0 - Pe1);
    end
end
S = 1 - F;
out.cap = (trapz(g, bsxfun(@rdivide, S, 1 + g)) + S(1, :) * log(1 + g1)) / log(2);
out.mean_snr = trapz(g, S) + S(1, :) * g1;
end
