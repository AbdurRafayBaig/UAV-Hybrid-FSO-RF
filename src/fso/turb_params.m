function T = turb_params(Cn2, lambda, L, model)
%TURB_PARAMS  Turbulence-fading parameters from the Rytov variance.
%
%   T = TURB_PARAMS(Cn2, lambda, L, model)
%     Cn2    refractive-index structure constant [m^-2/3]
%     lambda wavelength [m]
%     L      link length [m]
%     model  'GG' (Gamma-Gamma, Eq. 18-20) or 'EW' (Exponentiated Weibull,
%            Eq. 40-45)
%
%   Rytov variance (Sec. 3.3): sigma_R^2 = 1.23 Cn2 k^(7/6) L^(11/6), k = 2*pi/lambda.
%   GG (plane wave, Eq. 19-20):
%     alpha = [exp(0.49 sR2/(1+1.11 sR^(12/5))^(7/6)) - 1]^-1
%     beta  = [exp(0.51 sR2/(1+0.69 sR^(12/5))^(5/6)) - 1]^-1
%   EW: shape parameters from Barrios & Dios (2012) as functions of the
%   scintillation index SI = 1/alpha + 1/beta + 1/(alpha*beta); the scale eta
%   is chosen numerically so that E[k_t] = 1.
%
%   Output T: model, sigR2, SI, and alpha/beta (GG) or a/b/eta (EW).

if nargin < 4, model = 'GG'; end
k = 2 * pi / lambda;
sR2 = 1.23 * Cn2 * k^(7/6) * L^(11/6);
sR = sqrt(sR2);
alpha = 1 / (exp(0.49 * sR2 / (1 + 1.11 * sR^(12/5))^(7/6)) - 1);
beta  = 1 / (exp(0.51 * sR2 / (1 + 0.69 * sR^(12/5))^(5/6)) - 1);
SI = 1/alpha + 1/beta + 1/(alpha*beta);

T.model = upper(model);
T.sigR2 = sR2;
T.SI = SI;
if sR2 < 1e-12
    T.model = 'NONE';            % no turbulence: k_t = 1
    return
end
switch T.model
    case 'GG'
        T.alpha = alpha;
        T.beta = beta;
    case 'EW'
        % Barrios & Dios, Opt. Express 20 (2012): a = alpha_EW, b = beta_EW
        % sigma_I^(2/3) = SI^(1/3), sigma_I^(2/6) = SI^(1/6)
        a = 7.220 * SI^(1/3) / gamma(2.487 * SI^(1/6) - 0.104);
        b = 1.012 * (a * SI)^(-13/25) + 0.142;
        % scale so that the mean is 1: E[I] = eta * m1 with m1 = E[I | eta = 1]
        f1 = @(x) a * b * x.^b .* exp(-x.^b) .* (1 - exp(-x.^b)).^(a - 1);  % x*pdf(x), eta = 1
        m1 = integral(f1, 0, Inf);
        T.a = a;
        T.b = b;
        T.eta = 1 / m1;
    otherwise
        error('turb_params:model', 'Unknown turbulence model "%s".', model);
end
end
