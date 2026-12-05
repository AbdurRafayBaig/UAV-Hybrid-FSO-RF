function T = link_budget_report(P, L)
%LINK_BUDGET_REPORT  Print the FSO and RF link budget of one hop for every weather.
%
%   T = LINK_BUDGET_REPORT(P, L) prints, for a hop of length L [m]
%   (default P.geo.D_sd), the FSO attenuation, geometric/pointing loss and
%   turbulence state, the RF path loss terms, and the mean SNRs at 0 dBm,
%   in both RF attenuation modes. Returns a struct array with the numbers.
%   (Brief, rule 3: print link budgets for every weather case.)

if nargin < 2, L = P.geo.D_sd; end
Ws = weather_table();
modes = {'paper', 'itu'};
fprintf('\nLink budget per hop, L = %.0f m, P_tx = 0 dBm per link\n', L);
fprintf('%-26s %8s %8s %7s %6s %9s | %6s %8s %7s %9s %9s\n', 'weather', ...
    'FSOatt', 'A0', 'sigR2', 'xi', 'FSO SNR', 'RFmode', 'FSPL', 'RFatt', 'Gp', 'RF SNR');
fprintf('%-26s %8s %8s %7s %6s %9s | %6s %8s %7s %9s %9s\n', '', ...
    '[dB]', '[dB]', '', '', '[dB]', '', '[dB]', '[dB]', '[dB]', '[dB]');
T = struct([]);
for i = 1:numel(Ws)
    W = Ws(i);
    F = fso_link(L, 'sd', W, P);
    snrF = P.fso.snr_1mW_dB + 20 * log10(F.kl * F.pe.A0);   % k_t = 1, no jitter
    for j = 1:numel(modes)
        Pm = P; Pm.rf.att_mode = modes{j};
        R = rf_link(L, 'sd', W, Pm);
        snrR = 10 * log10(R.snr_per_W * 1e-3);
        fprintf('%-26s %8.1f %8.1f %7.3f %6.2f %9.1f | %6s %8.1f %7.1f %9.1f %9.1f\n', ...
            W.label, F.loss_dB, 20 * log10(F.pe.A0), F.turb.sigR2, F.pe.xi, snrF, ...
            modes{j}, R.fspl_dB, R.weather_loss_dB, R.Gp_dB, snrR);
        k = numel(T) + 1;
        T(k).weather = W.name; T(k).rf_mode = modes{j};
        T(k).fso_loss_dB = F.loss_dB; T(k).A0_dB = 20 * log10(F.pe.A0);
        T(k).fso_snr_dB = snrF; T(k).rf_loss_dB = R.fspl_dB + R.weather_loss_dB;
        T(k).rf_snr_dB = snrR;
    end
end
fprintf(['(FSO SNR: mean-free-turbulence value Psi_1mW*(k_l*A0)^2; RF SNR: mean ' ...
         'Nakagami SNR incl. %.0f dB misc. loss)\n\n'], P.rf.misc_loss_dB);
end
