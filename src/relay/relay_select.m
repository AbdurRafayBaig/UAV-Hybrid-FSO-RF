function g = relay_select(mode, S, E, D, P, th)
%RELAY_SELECT  Per-realisation path choice of the relay-selection modes (Sec. 3.5.2).
%
%   g = RELAY_SELECT(mode, S, E, D, P, th)
%     mode  'maxmin', 'adaptive', 'energy', 'multiobjective' (also used for
%           'weighted', with S built from the weighted hop SNRs)
%     S     N x n weakest-hop SNR of every path (min_h Psi(g,h)), n realisations
%     E     N x 1 path energy E_g [J] (Eq. 81)
%     D     N x 1 path delay sum(t) [s] (Eq. 84)
%     P     parameters (P.relay.* weights and references)
%     th    threshold used by 'adaptive' (psi_th_adapt, Eq. 71)
%   g     1 x n index of the chosen path
%
%   maxmin          argmax_g S                                      (Eq. 89)
%   adaptive        first g with S >= th, else argmax_g S           (Eq. 72-73)
%   energy          argmax_g S / E_g                                (Eq. 82)
%   multiobjective  argmax_g wP S/Psi_ref + wE E_ref/E_g + wD D_ref/D_g (Eq. 84)

[N, n] = size(S);
E = E(:); D = D(:);
switch lower(mode)
    case {'maxmin', 'weighted', 'dynamic', 'baseline'}
        [~, g] = max(S, [], 1);
    case 'adaptive'
        ok = S >= th;
        [anyok, first] = max(ok, [], 1);      % first true row
        [~, g] = max(S, [], 1);
        g(anyok) = first(anyok);
    case 'energy'
        [~, g] = max(S ./ repmat(E, 1, n), [], 1);
    case 'multiobjective'
        R = P.relay;
        U = R.w_psi * S / R.psi_ref + repmat(R.w_E * R.E_ref ./ E + R.w_D * R.D_ref ./ D, 1, n);
        [~, g] = max(U, [], 1);
    otherwise
        error('relay_select:mode', 'Unknown mode "%s".', mode);
end
if N == 1, g = ones(1, n); end
end
