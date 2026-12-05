function [Pe, dPe, Pe0] = ber_mod(gam, mod, form)
%BER_MOD  Conditional BER of a modulation at SNR gam (Eq. 97 / 99).
%
%   [Pe, dPe, Pe0] = BER_MOD(gam, mod, form)
%     mod   'QPSK', '16-QAM', 'D-QPSK', 'pi/4-DQPSK'
%     form  'paper'    : exactly Eq. 97/99 of the paper
%                          QPSK        Q(sqrt(g))
%                          16-QAM      3/8 erfc(sqrt(g/10))
%                          D-QPSK      1/2 exp(-g)
%                          pi/4-DQPSK  1/2 exp(-g/2)
%           'standard' : textbook Gray-coded forms. QPSK and 16-QAM are
%                        the same as above; for differential detection of
%                        D-QPSK and pi/4-DQPSK the usual approximation
%                        Pb = Q(sqrt(0.586 g)) (Proakis), 2.3 dB worse
%                        than coherent QPSK, is used instead of exp(-g).
%   Outputs
%     Pe   conditional BER
%     dPe  -dPe/dg (>= 0), used by avg_ber_from_cdf
%     Pe0  Pe at g = 0

if nargin < 3, form = 'paper'; end
g = max(gam, 0);
std_form = strcmpi(form, 'standard');
key = lower(strrep(mod, ' ', ''));
if std_form && any(strcmp(key, {'d-qpsk', 'pi/4-dqpsk'}))
    key = 'q0586';
end
switch key
    case 'qpsk'
        Pe = 0.5 * erfc(sqrt(g / 2));
        dPe = exp(-g / 2) ./ (2 * sqrt(2 * pi * g));
        Pe0 = 0.5;
    case '16-qam'
        Pe = 3/8 * erfc(sqrt(g / 10));
        dPe = 3 / (8 * sqrt(pi)) * exp(-g / 10) ./ sqrt(10 * g);
        Pe0 = 3/8;
    case 'd-qpsk'
        Pe = 0.5 * exp(-g);
        dPe = 0.5 * exp(-g);
        Pe0 = 0.5;
    case 'pi/4-dqpsk'
        Pe = 0.5 * exp(-g / 2);
        dPe = 0.25 * exp(-g / 2);
        Pe0 = 0.5;
    case 'q0586'
        c = 0.586;
        Pe = 0.5 * erfc(sqrt(c * g / 2));
        dPe = sqrt(c) * exp(-c * g / 2) ./ (2 * sqrt(2 * pi * g));
        Pe0 = 0.5;
    otherwise
        error('ber_mod:mod', 'Unknown modulation "%s".', mod);
end
dPe(g == 0) = 0;      % integrable singularity handled by the lower-tail term
end
