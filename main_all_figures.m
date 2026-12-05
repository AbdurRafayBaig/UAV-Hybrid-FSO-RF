function main_all_figures(mode)
%MAIN_ALL_FIGURES  Run all phases end to end: tests, link budgets, every figure, Tables 3-15.
%
%   main_all_figures          full run (1e6 Monte-Carlo samples per link)
%   main_all_figures('quick') 2e4 Monte-Carlo samples (fast check of the pipeline)
%
%   Phase A: Figs. 3-17, 25, 27 and Tables 3-15
%   Phase B: Figs. 18-24, 26 (relay-selection modes)
%   Phase C: Fig. 29(a-d) (WRMSPO-DRS vs PSO, PGD and a fixed altitude)
%   Output goes to results/ (PNG + .fig + CSV per figure, summary_tables.md).
%   Reference: Negassa, Gelmecha, Singh, Physical Communication 75 (2026) 103040.

if nargin < 1, mode = 'full'; end
t0 = tic;
setup_paths();
P = default_params();
if strcmpi(mode, 'quick')
    P.sim.N_mc = 2e4;
    P.opt.n_seeds = 3;
end
fprintf('Run (%s): N_mc = %g, RF attenuation mode = %s\n', mode, P.sim.N_mc, P.rf.att_mode);

run_all_tests();
link_budget_report(P);

phases = {
  'A', {@fig03_ber_mod_clear, @fig04_ber_mod_dust, @fig05_ber_mod_fog, @fig06_ber_mod_rain, ...
        @fig07_hybrid_ber_m2, @fig08_hybrid_ber_m3, @fig09_outage_m2, @fig10_outage_m3, ...
        @fig11_ber_vs_velocity, @fig12_snr_vs_altitude, ...
        @fig13_ber_relay_D20_m2, @fig14_ber_relay_D30_m2, @fig15_outage_relay_D30_m2, ...
        @fig16_outage_relay_D20_m3, @fig17_outage_aperture, @fig25_outage_pointing, ...
        @fig27_outage_vs_altitude_modes};
  'B', {@fig18_outage_velocity_1hop2, @fig19_outage_velocity_3hop1, @fig20_outage_adaptive, ...
        @fig21_outage_weighted, @fig22_outage_energy, @fig23_outage_multiobjective, ...
        @fig24_outage_dynamic, @fig26_ber_vs_velocity_Dv};
  'C', {@fig29_wrmspo}};
for ph = 1:size(phases, 1)
    tp = tic;
    fprintf('\n===== Phase %s =====\n', phases{ph, 1});
    figs = phases{ph, 2};
    for i = 1:numel(figs)
        t = tic;
        fprintf('%s\n', func2str(figs{i}));
        figs{i}(P);
        fprintf('  (%.1f s)\n', toc(t));
    end
    if strcmp(phases{ph, 1}, 'A')
        make_summary_tables(P);
    end
    fprintf('Phase %s done in %.1f min.\n', phases{ph, 1}, toc(tp) / 60);
end
fprintf('\nAll phases done in %.1f min.\n', toc(t0) / 60);
end
