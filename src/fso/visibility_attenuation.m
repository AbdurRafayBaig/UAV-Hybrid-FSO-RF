function att_dBkm = visibility_attenuation(vis_km, lambda, model)
%VISIBILITY_ATTENUATION  FSO attenuation from visibility (Eq. 13-16) [dB/km].
%
%   att = VISIBILITY_ATTENUATION(vis_km, lambda, model)
%     vis_km  visibility Omega [km] (scalar or array)
%     lambda  wavelength [m]
%     model   'eq16' : p exactly as written in Eq. 16 of the paper
%                      (p = 0.585*Omega^(1/3) for Omega < 6 km, which is
%                      Kruse's coefficient - see README "Deviations")
%             'kim'  : Kim et al. (2001) coefficient, as in the reference
%                      repo third_party/FSO-Simulator-MATLAB
%
%   beta = 3.91/Omega * (lambda/550 nm)^(-p)   [1/km]   (Eq. 13/15)
%   att  = 10*log10(e) * beta                  [dB/km]

if nargin < 3, model = 'eq16'; end
lam_nm = lambda * 1e9;
p = zeros(size(vis_km));
for i = 1:numel(vis_km)
    V = vis_km(i);
    switch lower(model)
        case 'eq16'
            if V < 6
                p(i) = 0.585 * V^(1/3);
            elseif V <= 50
                p(i) = 1.3;
            else
                p(i) = 1.6;
            end
        case 'kim'
            if V > 50
                p(i) = 1.6;
            elseif V > 6
                p(i) = 1.3;
            elseif V > 1
                p(i) = 0.16 * V + 0.34;
            elseif V > 0.5
                p(i) = V - 0.5;
            else
                p(i) = 0;
            end
        otherwise
            error('visibility_attenuation:model', 'Unknown model "%s".', model);
    end
end
beta = 3.91 ./ vis_km .* (lam_nm / 550).^(-p);      % [1/km]
att_dBkm = 10 * log10(exp(1)) * beta;
end
