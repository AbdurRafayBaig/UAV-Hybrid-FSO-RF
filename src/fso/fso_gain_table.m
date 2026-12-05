function Tab = fso_gain_table(F)
%FSO_GAIN_TABLE  Tabulate log G(z) = log P(k_t * k_e <= z) for one FSO hop.
%
%   Tab = FSO_GAIN_TABLE(F) with F from fso_link. Conditioning on k_t and
%   using the closed-form pointing-error CDF F_ke(x) = min(1, (x/A0)^xi^2):
%
%       G(z) = int_0^inf f_kt(t) * min(1, (z/(A0 t))^(xi^2)) dt
%
%   This single integral replaces the Meijer-G closed forms (Eq. 36-39, 43),
%   which are slow and unstable to evaluate. It is computed on a log grid
%   t = e^s with the trapezoid rule and a log-sum-exp scaling, so values far
%   below realmin (deep outage tails) remain accurate.
%
%   Output Tab: logz (column grid), logG (same size, <= 0).

logz = linspace(log(1e-30), log(1e4), 1200).';
A0 = F.pe.A0;
xi2 = F.pe.xi^2;

Tab.closed = false;
if strcmp(F.turb.model, 'NONE') || F.turb.sigR2 < 1e-12
    % no turbulence (k_t = 1): G(z) = min(1, (z/A0)^xi^2) exactly; it is
    % evaluated in closed form by fso_cdf (a step when xi = Inf).
    Tab.closed = true;
    Tab.logA0 = log(A0);
    Tab.xi2 = xi2;
    return
end

s = linspace(log(1e-45), log(1e3), 8000);       % t = exp(s)
ds = s(2) - s(1);
base = turb_logpdf(exp(s), F.turb) + s;          % log(f(t) * t), 1 x ns
w = ones(1, numel(s)); w([1 end]) = 0.5;         % trapezoid weights

logG = zeros(size(logz));
chunk = 150;
for i0 = 1:chunk:numel(logz)
    idx = i0:min(i0 + chunk - 1, numel(logz));
    lz = logz(idx);
    if isinf(xi2)
        pen = zeros(numel(idx), numel(s));
        pen(bsxfun(@gt, s, lz - log(A0))) = -Inf;
    else
        pen = xi2 * min(0, bsxfun(@minus, lz - log(A0), s));   % log min(1,(z/(A0 t))^xi2)
    end
    v = bsxfun(@plus, base, pen);
    m = max(v, [], 2);
    m(~isfinite(m)) = 0;
    logG(idx) = m + log(ds * (exp(bsxfun(@minus, v, m)) * w.'));
end
logG = min(logG, 0);
Tab.logz = logz;
Tab.logG = logG;
end
