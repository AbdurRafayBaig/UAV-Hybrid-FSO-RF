# UAV-assisted Hybrid FSO/RF Communication: MATLAB reproduction

NGCN course project. A MATLAB simulation of

> W. G. Negassa, D. J. Gelmecha, R. S. Singh, "Design and performance of UAV-employed hybrid FSO/RF systems for weather-resilient 6G and beyond networks", *Physical Communication* 75 (2026) 103040. doi:10.1016/j.phycom.2026.103040

The paper's code is not public. Everything here is written from the equations in the paper (equation numbers below refer to it). The goal is to reproduce the **trends**: curve shapes and the ordering of cases. The paper's absolute numbers are not physically reachable (see [Deviations](#deviations-from-the-paper)).

**Status:** all three phases are implemented and tested.
- Phase A (core): Figs. 3-17, 25, 27 and Tables 3-15.
- Phase B (relay-selection modes): Figs. 18-24 and 26.
- Phase C (optimisation): Fig. 29(a-d), WRMSPO-DRS against plain PSO, PGD and a fixed-altitude design. The paper's DRL baselines and Fig. 28 are out of scope (brief, Sec. 3).

## How to run

```matlab
cd NGCN_Project
main_all_figures            % tests + link budgets + every figure of Phases A, B, C + tables (full, 1e6 MC samples)
main_all_figures('quick')   % same pipeline with 2e4 MC samples, for a fast check
run_all_tests               % tests only (after setup_paths)
```

Single figure: `setup_paths; fig09_outage_m2` (each script accepts an optional parameter struct, e.g. `P = default_params(); P.rf.att_mode = 'itu'; fig09_outage_m2(P)`).

**Requirements:** MATLAB R2016b or newer (implicit expansion), or GNU Octave 8+. **No toolbox is needed**: Gamma variates use our own Marsaglia-Tsang sampler, and only base functions (`gammainc`, `besselk`, `erfc`, `integral`, `expint`) are used. The whole project was developed and tested in GNU Octave 11.1 (Ubuntu under WSL) and is written to run unchanged in MATLAB.

## Project layout

```
src/params    default_params.m (every parameter; assumed ones marked "% ASSUMED (not in paper)"), weather_table.m,
              weather_from_visibility.m (fog case for a given visibility, Fig. 29a)
src/geometry  uav_geometry.m                Eq. 1-2: hop lengths, link types, elevation
              los_probability.m             line-of-sight probability (Al-Hourani; Phase C option)
src/fso       visibility_attenuation.m      Eq. 13-16 (and Kim)
              turb_params / turb_logpdf / turb_samples   Eq. 18-20 (Gamma-Gamma), Eq. 40-45 (Exp. Weibull)
              pointing_params.m             Eq. 21-27
              fso_link.m                    Eq. 8-31 per hop (attenuation, turbulence, pointing + mobility jitter, AoA)
              fso_gain_table.m, fso_cdf.m   analytical FSO SNR CDF (single integral, no Meijer-G)
              fso_gain_samples.m            Monte-Carlo samples of k_t k_e k_a
src/rf        rf_link.m                     Eq. 58-66: 60 GHz path gain, Nakagami-m, Doppler (Eq. 69-70)
              itu_attenuation.m             ITU-R P.676 / P.838 / P.840 at 60 GHz
              rf_cdf.m, rf_snr_samples.m, doppler_sicf.m
              hv_cn2.m, path_cn2.m          Hufnagel-Valley Cn2(h), path-weighted per slant hop (Eq. 51-52; Phase C)
src/hybrid    sc_cdf.m, hop_cdf.m           Eq. 67-68 selection combining (hop_cdf adds the optional blockage)
src/relay     eq_snr_cdf.m                  Eq. 89-90 max-min CDF of N paths x M hops
              relay_mode_outage.m           analytical outage of the five relay modes + baseline (Eq. 71-88)
              relay_select.m, path_costs.m  per-realisation selection rules, path energy and delay (Eq. 72-85)
              mc_relay_modes.m              Monte-Carlo of all modes (validation)
              weighted_hop_cdf.m, weighted_weight.m, hop_mean_snr.m   weighted-SNR mode (Eq. 78-80)
              psi_th_adapt.m                Eq. 71
src/opt       opt_setup, opt_surface, opt_eval   Phase C problem (Eq. 103, 116) on an analytical response surface
              opt_swarm.m                   PSO and WRMSPO-DRS (PSO + proximal gradient + weather-adaptive step, Eq. 113-119)
              opt_pgd.m, opt_grad.m         projected gradient (Eq. 104-110)
              slipt_power.m, opt_compare.m  SLIPT harvested power (Eq. 53-57), method comparison
src/metrics   ber_mod.m (Eq. 97/99), cdf_metrics.m (BER, capacity Eq. 93, mean SNR), energy_eff.m (Eq. 94)
src/sim       make_config, build_path, analytic_sweep, mc_sweep, run_sweep, link_budget_report
src/util      rand_gamma, set_seed, plotting and file helpers
experiments   one script per paper figure + make_summary_tables.m
tests         run_all_tests.m + test_*.m
results       PNG + .fig + CSV of every figure, summary_tables.md
third_party   FSO-Simulator-MATLAB (reference only, unmodified)
```

## Method

**Per hop.** FSO SNR `Psi_F = Psi_1mW (W0/1 mW)^2 k^2`, `k = k_l k_t k_e k_a` (Eq. 8, 31):
- `k_l`: Beer-Lambert (Eq. 12), with the Table 2 attenuation (default) or the visibility models.
- `k_t`: Gamma-Gamma with `alpha`, `beta` from the Rytov variance (Eq. 18-20). Exponentiated Weibull is an option: `P.fso.turb_model = 'EW'`.
- `k_e`: Rayleigh pointing error (Eq. 21-27). The beam radius grows with distance, and the jitter variance grows with UAV/user velocity variance (Eq. 22-23).
- `k_a`: angle of arrival. Eq. 30 is two point masses, so `k_a = 0` with probability `exp(-FOV^2/2 sigma_a^2)` and `k_a = 1` otherwise.

RF SNR `Psi_R = Wm 10^(Gp/10) / sigma_m^2 * z^2`, with `z^2 ~ Gamma(m, 1/m)` (Eq. 59-62). A Doppler inter-carrier-interference penalty is applied when the nodes move (Eq. 69-70).

**Hybrid and relaying.** Selection combining `Psi_SC = max(Psi_F, Psi_R)`, `F_SC = F_F F_R` (Eq. 67-68). N parallel decode-and-forward paths of M hops each give `Psi_eq = max_g min_h Psi_SC` with CDF `F_eq = prod_g [1 - prod_h (1 - F_gh)]` (Eq. 89-90).

**Analytical evaluation.**
- FSO CDF: `P(k_t k_e <= z) = int f_kt(t) min(1, (z/(A0 t))^xi^2) dt`. This single integral uses the closed-form pointing-error CDF. It is computed in log space, once per hop, and interpolated for every power.
- RF CDF: `gammainc`.
- All metrics come from the CDF through exact identities:
  - BER: `E[Pe] = int -Pe'(g) F(g) dg`
  - Capacity: `E[log2(1+Psi)] = 1/ln2 int (1-F)/(1+g) dg`
  - Outage: `F_eq(Psi_th)`, evaluated with `log1p`/`expm1`

  This keeps outage values down to 1e-40 and below accurate. Plots are clipped at 1e-40, and the clip is noted on the figure.

**Monte-Carlo validation.** 1e6 samples per link, reused across power points (common random numbers). MC points (black x) are drawn only where at least 10 events back them. The tests check analytical vs MC agreement: FSO CDF, SC CDF, Eq. 90, BER and capacity.

**Relay-selection modes (Phase B, Sec. 3.5.2).** Each mode has an analytical outage (`relay_mode_outage`) and a Monte-Carlo version that applies the selection rule to every channel realisation (`mc_relay_modes` + `relay_select`). `test_relay_modes_mc` checks that the two agree.
- Mode 1, adaptive threshold (Eq. 71-74): use the first path whose weakest hop reaches `Psi_th_adapt = Psi_th / (1 + k (w_sv^2 + w_Dv^2) / v_ref^2)`, else the max-min path. Outage is judged at `Psi_th_adapt`, as Eq. 74 does.
- Mode 2, weighted SNR (Eq. 78-80): per hop `Psi_w = w_F Psi_F + (1 - w_F) Psi_R`, then max-min over paths. The CDF of the weighted sum is a Stieltjes integral, `int F_F((t - b y)/a) dF_R(y)`.
- Mode 3, energy-efficient (Eq. 81-83): `argmax_g min_h Psi / E_g`.
- Mode 4, multi-objective (Eq. 84-85): `argmax_g w_Psi min Psi/Psi_ref + w_E E_ref/E_g + w_D D_ref/D_g`.
- Mode 5, dynamic multi-hop (Eq. 86-88): per realisation, the better of the direct S-D link and the relay set.
- Baseline (Fig. 23): one fixed relay (S-R-D), no selection.

**Optimisation (Phase C, Sec. 4.2, 5, Algorithm 1).**
- **Problem.** Choose the common UAV altitude `H` in [100, 1000] m, the transmit power `p` in [-10, 10] dBm and the relay mode. Maximise `f = lambda1 min(-log10 Pout, 12)/12 + lambda2 EE/EE_max` (Eq. 103, 116).
- **Altitude effects** (`opt_setup`):
  - the Hufnagel-Valley Cn^2(h) profile (Eq. 51-52): turbulence weakens with height;
  - Al-Hourani line-of-sight blockage of the ground-to-UAV hops: low elevation means a blocked hop (FSO cut, RF + 20 dB);
  - hover power `kappa_h H^2` (Eq. 81), which pushes the other way.

  Together they give two competing optima: low H saves energy, high H gives reliability.
- **Response surface.** `opt_surface` evaluates outage, capacity, power and SLIPT harvest analytically on an (H, p) grid. The optimisers work on its bilinear interpolation, which makes one evaluation about 0.4 ms.
- **Methods:**
  - **WRMSPO-DRS** (`opt_swarm`, `prox = true`): one PSO sub-swarm per relay mode, and the DRS step keeps the mode with the best `f`. After every PSO move each particle takes a proximal-gradient step `u <- Proj((u + a_k grad f + rho a_k b)/(1 + rho a_k))`, with the weather-adaptive step `a_k = alpha0/(k + beta_Omega)` and `beta_Omega = beta0/Omega` (Eq. 113, 114, 119). The personal bests are refined by projected gradient steps. It starts from a Latin hypercube, the worse half of a stalled sub-swarm is re-scattered, and SLIPT power is credited (Eq. 115).
  - **PSO**: plain PSO, max-min, no SLIPT.
  - **PGD**: projected gradient (Eq. 104-110).
  - **Fixed altitude**: 500 m, 0 dBm.
- **Validation.** `test_phase_c` checks the HV profile, the LoS model, the blockage CDF against Monte-Carlo, and that WRMSPO-DRS reaches the brute-force optimum of a small surface.

## Figure map

| Paper | Script | Setting |
|---|---|---|
| Fig. 3-6 | `fig03_ber_mod_clear` ... `fig06_ber_mod_rain` | direct 1 km hybrid link, m = 2, 4 modulations |
| Fig. 7-8 | `fig07_hybrid_ber_m2`, `fig08_hybrid_ber_m3` | QPSK, 4 weathers |
| Fig. 9-10 | `fig09_outage_m2`, `fig10_outage_m3` | threshold 10 dB, 4 weathers |
| Fig. 11 | `fig11_ber_vs_velocity` | one-hop UAV relay, 0 dBm, omega_Dv^2 = 10, 5 weathers |
| Fig. 12 | `fig12_snr_vs_altitude` | S-R-D, 1 km per hop, 0 dBm, mean end-to-end SNR |
| Fig. 13-16 | `fig13_ber_relay_D20_m2`, `fig14_ber_relay_D30_m2`, `fig15_outage_relay_D30_m2`, `fig16_outage_relay_D20_m3` | 5 relay configurations, clear air, 1 km end to end |
| Fig. 17 | `fig17_outage_aperture` | direct vs 5 hops x 2, D = 0.1 / 0.3 m, 5 km |
| Fig. 25 | `fig25_outage_pointing` | direct vs 5 hops x 2, sigma_s = 0.2 / 0.5 m, 5 km |
| Fig. 27 | `fig27_outage_vs_altitude_modes` | 3 hops x 1, relay modes vs altitude 0.1-1 km |
| Fig. 18-19 | `fig18_outage_velocity_1hop2`, `fig19_outage_velocity_3hop1` | 4 relay modes vs w_sv^2 = 0-50, w_Dv^2 = 10, 0 dBm, clear air |
| Fig. 20-24 | `fig20_outage_adaptive`, `fig21_outage_weighted`, `fig22_outage_energy` (+ `fig22b_outage_vs_energy`), `fig23_outage_multiobjective` (+ baseline), `fig24_outage_dynamic` | one mode each, 5 relay configurations, -30..40 dBm, 1 km per hop |
| Fig. 26 | `fig26_ber_vs_velocity_Dv` | BER vs w_sv^2 for w_Dv^2 = 10, 15, 20 |
| Fig. 29 | `fig29_wrmspo` -> `fig29a`...`fig29d` | WRMSPO-DRS vs PSO / PGD / fixed altitude: outage vs visibility, EE vs hops, residual energy vs time, outage vs iterations |
| Tables 3-15 | `make_summary_tables` | `results/summary_tables.md`, ours next to the paper's |

## Parameters

All values are in `src/params/default_params.m` and `src/params/weather_table.m`. Table 2 values are used as given. The values the paper does not specify, all marked `% ASSUMED (not in paper)`, are:

| Parameter | Value | Why |
|---|---|---|
| FSO SNR at 1 mW, unit channel (`snr_1mW_dB`) | 61 dB | Calibration. With Table 2's sigma_0^2 = 1e-4 A^2/Hz and a physical responsivity, Eq. 8 gives SNR << 0 dB at every power the paper plots. Set so that the -30...0 dBm sweep spans the BER waterfall like the paper's figures |
| RF noise figure + implementation loss (`misc_loss_dB`) | 17 dB | Calibration. Table 2's budget (45 dBi + 45 dBi, -85 dBm) gives 47 dB SNR at 0 dBm over 1 km, so every curve would be flat |
| Beam divergence 1.5 mrad, waist 2 cm | | typical UAV FSO terminal; at 1 km xi^2 is about 14 (0.2 m jitter) and 2.3 (0.5 m), around the turbulence beta of about 6, so pointing error visibly matters (Fig. 25) |
| FOV 10 mrad, AoA std 2 mrad | | AoA outage about 4e-6 |
| angular misalignment 50 urad, tau = 0.1 s | | Eq. 22-23 |
| Doppler symbol rate 15 kHz | | Eq. 69-70 |
| ground source Hs = 0, default H_UAV = 200 m | | Table 2 lower end |
| v_ref^2 = 10, Fig. 27 velocity variance 10 | | brief Sec. 6.8 |
| B = 1 GHz, 1 W circuit power per link, hover 100 W at 500 m (kappa_h H^2) | | Eq. 81, 91, 94 |
| light / moderate fog: visibility 1.0 / 0.5 km, LWC 0.05 / 0.2 g/m^3 | | Fig. 11 only |
| slot time 1 ms; w_Psi, w_E, w_D = 0.5, 0.3, 0.2; Psi_ref = 10, E_ref = 0.1 J, D_ref = 1 ms | | modes 3-4 (Eq. 81-85), brief Sec. 6.8 |
| Phase C: HV wind 21 m/s; Al-Hourani suburban a = 4.88, b = 0.43; NLoS +20 dB | | altitude trade-off (Fig. 29) |
| Phase C: lambda1 = 0.6, lambda2 = 0.4, reliability target 1e-12; 12 particles; w = 0.7, c1 = c2 = 1.5; alpha0 = 0.5, beta0 = 2, rho = 1 | | Eq. 113-119 |
| SLIPT eta = 0.5; battery 200 Wh; fixed baseline 500 m | | Eq. 53-57, Fig. 29c |

## Deviations from the paper

1. **Outage formula typo.** Eq. 74, 80, 83, 85 and 88 write `1 - [prod_h(1-F)]^N`. That is the probability that *some* link fails, and it gets worse as relays are added. We use Eq. 90 `prod_g [1 - prod_h(1-F_gh)]`, the correct max-min CDF (`test_maxmin_mc` checks it against Monte-Carlo).
2. **Unphysical magnitudes.** The paper reports SNRs of 120-220 dB (Fig. 12), capacities of 80-100 b/s/Hz (which would need about 300 dB of SNR), outages of 1e-30 to 1e-46, and energy efficiencies of 1e12 b/J. None of these can come from a link budget. We use a physical budget with two calibration constants and compare trends.
3. **Altitude.** The text says higher altitude improves SNR, but Fig. 12 shows SNR falling with altitude. We follow the physics: the slant ranges of Eq. 1 grow with altitude, so the SNR falls (Figs. 12 and 27).
4. **RF attenuation in Table 2.** The paper's values are used by default (`P.rf.att_mode = 'paper'`). `'itu'` mode instead uses:
   - ITU-R P.676 oxygen: about 15 dB/km in *every* weather. This is what Table 2 labels "15 dB/km (fog)".
   - P.838 rain: 17.2 dB/km at 50 mm/h (Table 2 says 1.2).
   - P.840 fog: about 1.2 dB/km at 0.5 g/m^3.
   - Dust: the paper's 6 dB/km is kept, as ITU-R has no dust model.
5. **Heavy fog FSO at 170 dB/km** (Table 2) means 170 dB of loss per km, so the FSO link is dead and all fog results are RF-only. The visibility models give about 21 dB/km (Eq. 16) or 34 dB/km (Kim) at 0.5 km. The paper value is kept; `P.fso.att_model = 'eq16' | 'kim'` switches. Dust (visibility 0.5 km, no dB/km value in Table 2) uses Eq. 16.
6. **Eq. 16 is Kruse, not Kim.** `p = 0.585 Omega^(1/3)` for Omega < 6 km is Kruse's coefficient. `'eq16'` implements it as written and `'kim'` implements Kim et al. (2001). Note: the reference repo uses `0.67 V + 0.34` for 1 < V < 6 km, where Kim's paper has `0.16 V + 0.34`. We use Kim's published value.
7. **Topology.** "M hops with N relays per hop" is modelled as N parallel paths of M hops, the end-to-end distance split equally over the hops (Eq. 1 slant ranges at the ends). "One hop with N relays" is a single hop per path (Eq. 86).
   - Figs. 13-16: 1 km end to end. With this distance the direct link of Fig. 13 matches the 1 km link of Figs. 7-10, as in the paper.
   - Figs. 17 and 25: 5 km end to end. This gives the five-hop path the 1 km hops of Table 2, and is consistent with the paper's direct link staying near 1e-1 to 1e-2 in those figures.
8. **Fig. 27 relay modes.**
   - Mode 1 (adaptive threshold) is evaluated at the mobility-adjusted threshold, as Eq. 74 does.
   - Mode 5 (dynamic) picks the better of the direct path and the 3-hop path.
   - With one relay per hop, modes 3 (energy-efficient) and 4 (multi-objective) have no choice and coincide. The paper's figure also shows them overlapping.
9. **BER.** Eq. 97/99 are used as written: D-QPSK `1/2 exp(-g)`, pi/4-DQPSK `1/2 exp(-g/2)`. `P.mod.ber_form = 'standard'` uses `Q(sqrt(0.586 g))` for differential detection. The paper's hybrid BER (Eq. 101-102) weights the link BERs by selection probabilities. For selection combining that equals `E[Pe(max(Psi_F, Psi_R))]`, which is what we compute exactly. Multi-hop BER uses the equivalent SNR of Eq. 89, as in the paper.
10. **Capacity** is `E[log2(1+Psi_eq)]` (Eq. 93), with no 1/M half-duplex factor, as in the paper. **Energy efficiency** is `B C / P_total`, including hover power. More UAVs therefore *cost* energy, which is the opposite of the paper's Tables 11 and 14; their 1e12 b/J cannot be reached.
11. **Not modelled:** beam wander (Eq. 51-52), imperfect CSI, the GP wind model, and FSO Doppler (phase drift does not affect intensity detection). The Hufnagel-Valley Cn^2(h) profile and SLIPT are used in Phase C only; Phases A and B keep Table 2's constant Cn^2 (`P.fso.cn2_profile = 'const'`).
12. **Weather ordering.** With Table 2's own RF values (fog 15 dB/km vs dust 6 dB/km) and FSO dead in both, heavy fog comes out worse than heavy dust, while the paper's Figs. 7-10 show the two close together. The calibration (FSO 61 dB at 1 mW, 17 dB extra RF loss) gives, at 0 dBm, m = 2: QPSK BER of about 5e-8 / 5e-6 / 4e-5 / 2.5e-3 and outage of about 1e-5 / 3e-4 / 3e-3 / 1e-1 (clear / rain / dust / fog), and BER of about 0.2 at -30 dBm, as in the paper.
13. **Relay ordering (Figs. 13-16).** As in the paper, every relay configuration beats the direct link, and the outage falls steeply with more parallel relays. In our model, three hops x four relays edge out five hops x two relays at high power, while the paper shows five hops x two lowest. With 4 parallel paths the diversity order (4 x the per-link order) exceeds that of 2 paths, even though 5 shorter hops have the better link budget. The kink in some curves is where the FSO angle-of-arrival floor (about 4e-6) is reached and the RF link takes over the slope.
14. **Fig. 27 ordering.** All four modes rise with altitude, and energy-efficient and multi-objective coincide, as in the paper. Dynamic multi-hop comes out lowest because it may also fall back on the direct path. The paper shows adaptive-threshold lowest.
15. **Adaptive threshold, Figs. 18-20 (Phase B).** Following Eq. 74, outage is judged at the lowered threshold `Psi_th_adapt`. As mobility grows the threshold drops, so the adaptive mode's outage *falls* slightly with w_sv^2, and it sits below max-min. The paper's Figs. 18-19 show adaptive as flat and worst, which contradicts its own Eq. 74 and its Fig. 27 (where adaptive is best). In Phase C all modes are instead compared at the nominal threshold, where adaptive "first acceptable path" selection is worse than max-min, as it should be.
16. **Weighted SNR (mode 2).** The paper's weights `w0 = 1 + g/g_ref`, `w_m = 1 - w0` make the RF weight negative. We use `w_F = E[Psi_F]/(E[Psi_F] + E[Psi_R])`, with `w_RF = 1 - w_F`. A weighted sum never beats `max(Psi_F, Psi_R)`, so mode 2 is slightly worse than selection combining. The paper's Fig. 21 shows all five configurations on one identical curve, which cannot hold for setups with different numbers of paths; ours differ.
17. **Modes 3-4 and the baseline.** All paths of a configuration share one geometry, so energy and delay are equal across paths, and modes 3 and 4 reduce to max-min (Figs. 22-23, as the overlapping curves in the paper's Figs. 19 and 27 also suggest). The rules are still implemented per realisation (`relay_select`) and checked by Monte-Carlo. Fig. 23's undefined "baseline" is a single fixed S-R-D relay with no selection. Fig. 22b adds outage vs slot energy, which is what "outage and energy use" asks for.
18. **Phase C model additions.** The paper's optimisation has no mechanism that rewards altitude except elevation angles. We add the Hufnagel-Valley profile (Eq. 51-52, in the paper) and Al-Hourani LoS blockage (not in the paper; a standard UAV model). Without them every method lands on the corner H = 100 m, p = 10 dBm and the comparison is trivial. Both are switched on only in Phase C (`opt_setup`).
19. **Phase C objective.** Eq. 116 adds terms with different units. We normalise them: reliability `min(-log10 Pout, 12)/12` and `EE/EE_max`, weighted 0.6/0.4. In poor visibility (Omega <= 0.5 km) the reliability term saturates early. WRMSPO-DRS then correctly prefers H = 100 m (cheap hovering) and accepts about 1e-3 outage, so Fig. 29a shows its outage *above* PSO there. That is the trade-off the objective encodes, not a failure. From Omega >= 1 km on it gives the lowest outage.
20. **SLIPT.** The physically harvested power is microwatts to milliwatts, while hover power is around 100 W. SLIPT therefore changes nothing in Fig. 29c (the curves with and without the SLIPT credit coincide). The paper's 35-70 % longer flight time cannot come from optical energy harvesting. The residual-energy differences in Fig. 29c come only from the chosen altitude (`kappa_h H^2`).
21. **WRMSPO-DRS details and baselines.** DRL baselines (MAPPO, MADDPG, federated MA-DRL) and Fig. 28 are replaced by PSO, PGD and a fixed altitude. The paper does not specify the algorithm completely. Our version adds a Latin-hypercube start, gradient refinement of personal bests, and restarts of stalled sub-swarms. With these it reaches the global optimum in 19 of 20 seeds on a two-optimum test surface, against 6 of 20 for plain PSO. One WRMSPO-DRS iteration costs about 20x the function evaluations of a PSO iteration (5 sub-swarms plus gradients), so Fig. 29d is per iteration, as in the paper, not per evaluation.
22. **Plotting.** Log axes are drawn as log10 values on a linear axis with `10^k` labels, because Octave's gnuplot backend drops ticks below 1e-12. The `.fig` files therefore hold log10 values; the CSVs hold the plain values.
23. **Paper text vs figures.** Where the discussion disagrees with the figures (for example "five-hop is worse" while Figs. 15-16 show it best, or "m = 2 achieves two orders better than m = 2"), we follow the figures and Table 2.

## Credits and references

- Target paper: Negassa, Gelmecha, Singh, Phys. Commun. 75 (2026) 103040.
- H. Wu et al., *Sensors* 23 (2023) 7638: N x M max-min selection-combining structure (paper ref. [7]).
- A. Alathwary, A. Altubaishi, *Alexandria Eng. J.* 101 (2024) 16-24: DF hybrid FSO/RF, GG + pointing error, Nakagami-m.
- M. Mansour Abadi, FSO-Simulator-MATLAB, https://github.com/MansourM61/FSO-Simulator-MATLAB (no license; used as a reference only, unmodified copy in `third_party/`). Used to cross-check the Kim attenuation, Gamma-Gamma and pointing-error models.
- ITU-R P.676 (gaseous attenuation), P.838-3 (rain), P.840 (cloud and fog).
- I. I. Kim, B. McArthur, E. Korevaar, SPIE 4214 (2001), visibility attenuation; R. Barrios, F. Dios, Opt. Express 20 (2012), Exponentiated Weibull; A. A. Farid, S. Hranilovic, JLT 25 (2007), pointing errors; G. Marsaglia, W. Tsang, ACM TOMS 26 (2000), Gamma sampler.
