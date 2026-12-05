function lp = turb_logpdf(x, T)
%TURB_LOGPDF  Natural log of the turbulence pdf f_kt(x), computed stably.
%
%   lp = TURB_LOGPDF(x, T) with T from turb_params.
%   GG (Eq. 18):
%     f(x) = 2 (ab)^((a+b)/2) / (Gamma(a)Gamma(b)) x^((a+b)/2-1) K_{a-b}(2 sqrt(ab x))
%     The exponentially scaled besselk(.,.,1) avoids underflow for large x.
%   EW (pdf behind Eq. 40):
%     f(x) = (a b/eta) (x/eta)^(b-1) exp(-(x/eta)^b) [1 - exp(-(x/eta)^b)]^(a-1)
%   x <= 0 returns -Inf.

lp = -Inf(size(x));
pos = x > 0;
xp = x(pos);
switch T.model
    case 'GG'
        a = T.alpha; b = T.beta;
        z = 2 * sqrt(a * b * xp);
        lp(pos) = log(2) + (a + b) / 2 * log(a * b) - gammaln(a) - gammaln(b) ...
                + ((a + b) / 2 - 1) * log(xp) ...
                + log(besselk(a - b, z, 1)) - z;
    case 'EW'
        a = T.a; b = T.b; eta = T.eta;
        u = (xp / eta).^b;
        % log(1 - exp(-u)) computed without cancellation for small u
        l1 = log(-expm1(-u));
        lp(pos) = log(a * b / eta) + (b - 1) * log(xp / eta) - u + (a - 1) * l1;
    otherwise
        error('turb_logpdf:model', 'Unknown turbulence model "%s".', T.model);
end
end
