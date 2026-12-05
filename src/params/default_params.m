function P = default_params()
%DEFAULT_PARAMS  All simulation parameters for the UAV hybrid FSO/RF model.
%
%   P = DEFAULT_PARAMS() returns a struct with every parameter used by the
%   simulator. Values taken from Table 2 of the target paper are marked
%   "% Table 2". Values the paper does not give are marked
%   "% ASSUMED (not in paper)" and are discussed in README.md.
%
%   Reference: Negassa, Gelmecha, Singh, "Design and performance of
%   UAV-employed hybrid FSO/RF systems for weather-resilient 6G and beyond
%   networks", Physical Communication 75 (2026) 103040.
%
%   Units: SI internally (m, W, Hz). Powers in sweeps are given in dBm.

%% ---------------- Simulation control ----------------
P.sim.P_dBm      = -30:1:0;      % transmit-power sweep (from the figures)
P.sim.P_mc_dBm   = -30:5:0;      % power points that also get Monte-Carlo markers
P.sim.N_mc       = 1e6;          % Monte-Carlo samples per link (brief: >= 1e6)
P.sim.seed       = 2026;         % RNG seed (reproducible results)
P.sim.mc_min_events = 10;        % show a MC point only if >= this many events
P.sim.outage_floor  = 1e-40;     % y-axis clip for outage plots (brief rule 2)
P.sim.gamma_min  = 1e-6;         % SNR grid (linear) used for CDF integrals
P.sim.gamma_max  = 1e12;
P.sim.n_gamma    = 2500;

%% ---------------- Geometry (Sec. 3.1, Eq. 1-2) ----------------
P.geo.Hs     = 0;                % source height [m]           % ASSUMED (not in paper): ground station
P.geo.H_uav  = 200;              % UAV altitude [m]             % Table 2 (200-1000 m, lower end as default)
P.geo.D_sd   = 1000;             % end-to-end ground distance [m] % Table 2 "1 km per hop" (see README)
P.geo.blockage = 'none';         % 'none' (paper) or 'alhourani' (LoS probability; used in Phase C) % ASSUMED (not in paper)
P.geo.los_a  = 4.88;             % Al-Hourani suburban fit a          % ASSUMED (not in paper): Al-Hourani 2014
P.geo.los_b  = 0.43;             % Al-Hourani suburban fit b          % ASSUMED (not in paper): Al-Hourani 2014
P.geo.nlos_dB = 20;              % extra RF loss of a blocked hop [dB]; FSO is cut % ASSUMED (not in paper)

%% ---------------- FSO link (Sec. 3.3) ----------------
P.fso.lambda     = 1550e-9;      % wavelength [m]               % Table 2
P.fso.D_rx       = 0.2;          % receiver aperture diameter [m] % Table 2 (0.1/0.2/0.3 m)
P.fso.Cn2        = 1.7e-14;      % refractive-index structure [m^-2/3] % Table 2
P.fso.turb_model = 'GG';         % 'GG' (Eq. 18-20) or 'EW' (Eq. 40-45)
P.fso.att_model  = 'table';      % 'table' (Table 2 dB/km), 'eq16' (Eq. 13-16), 'kim'
P.fso.noise_var  = 1e-4;         % sigma_0^2 [A^2/Hz]           % Table 2 (kept for Eq. 8)
% Eq. 8: Psi = 2*W0^2*sigma^2/sigma_0^2 * k^2. With the paper's sigma_0^2 and
% any physical detector response sigma (~1 A/W) the SNR would be far below
% 0 dB, so the ratio sigma^2/sigma_0^2 is set through one calibration value:
P.fso.snr_1mW_dB = 61;           % 2*W0^2*sigma^2/sigma_0^2 at W0 = 1 mW [dB] % ASSUMED (not in paper): calibration
P.fso.theta_div  = 1.5e-3;       % beam divergence (half-angle) [rad] % ASSUMED (not in paper)
P.fso.w0         = 0.02;         % beam waist at the transmitter [m]  % ASSUMED (not in paper)
P.fso.sigma_pe   = 0.2;          % pointing-error (jitter) std [m]    % Table 2 / Fig. 25 (0.2, 0.5 m)
P.fso.sigma_theta = 50e-6;       % angular misalignment std (Eq. 23) [rad] % ASSUMED (not in paper)
P.fso.fov        = 10e-3;        % receiver field of view (half-angle) [rad] % ASSUMED (not in paper)
P.fso.sigma_aoa  = 2e-3;         % AoA fluctuation std (Eq. 29) [rad] % ASSUMED (not in paper)
P.fso.cn2_profile = 'const';     % 'const' (Table 2 Cn2 on every hop) or 'hv' (Hufnagel-Valley, Eq. 51-52; Phase C)
P.fso.v_wind     = 21;           % HV rms wind speed [m/s] (HV-5/7)  % ASSUMED (not in paper)

%% ---------------- Optimisation, Phase C (Sec. 4.2, 5, Algorithm 1) ----------------
P.opt.H_range    = [100 1000];   % UAV altitude bounds [m]          % Table 2 (200-1000 m) / Fig. 27 (0.1-1 km)
P.opt.p_range    = [-10 10];     % transmit power bounds per link [dBm] % ASSUMED (not in paper)
P.opt.H_grid     = [100:25:400 500:100:1000];  % surrogate grid in altitude        % ASSUMED (not in paper)
P.opt.p_grid     = -10:2:10;     % surrogate grid in power [dBm]     % ASSUMED (not in paper)
P.opt.lambda1    = 0.6;          % weight of reliability, min(-log10 Pout, T)/T (Eq. 116) % ASSUMED (not in paper)
P.opt.lambda2    = 0.4;          % weight of EE / EE_max (Eq. 116)  % ASSUMED (not in paper)
P.opt.rel_target = 12;           % reliability term saturates at Pout = 1e-12 % ASSUMED (not in paper)
P.opt.n_particles = 12;          % swarm size                       % ASSUMED (not in paper)
P.opt.n_iter     = 500;          % iterations (Fig. 29d: 0-500)     % Fig. 29(d)
P.opt.pso_w      = 0.7;          % PSO inertia                      % ASSUMED (not in paper)
P.opt.pso_c1     = 1.5;          % PSO cognitive coefficient        % ASSUMED (not in paper)
P.opt.pso_c2     = 1.5;          % PSO social coefficient           % ASSUMED (not in paper)
P.opt.alpha0     = 0.5;          % step alpha_k = alpha0/(k + beta_Omega) (Eq. 113) % ASSUMED (not in paper)
P.opt.beta0      = 2;            % beta_Omega = beta0 / Omega[km] (lower visibility -> smaller steps) % ASSUMED (not in paper)
P.opt.rho        = 1;            % proximal weight toward the particle best (Eq. 114, 119) % ASSUMED (not in paper)
P.opt.slipt_eta  = 0.5;          % SLIPT conversion efficiency eta (Eq. 53-57) % ASSUMED (not in paper): brief Sec. 6.8
P.opt.battery_Wh = 200;          % UAV battery for the residual-energy plot (Fig. 29c) % ASSUMED (not in paper)
P.opt.H_fixed    = 500;          % fixed-altitude baseline [m]      % ASSUMED (not in paper)
P.opt.ref_steps  = 3;            % WRMSPO-DRS gradient refinements of the personal bests per iteration % ASSUMED (not in paper)
P.opt.ref_step_min = 0.02;       % minimum refinement step (normalised units) % ASSUMED (not in paper)
P.opt.stall_iter = 15;           % WRMSPO-DRS restarts the worse half after this many idle iterations % ASSUMED (not in paper)
P.opt.n_seeds    = 10;           % independent optimiser runs averaged in Fig. 29(d) % ASSUMED (not in paper)

%% ---------------- RF link (Sec. 3.4) ----------------
P.rf.fc          = 60e9;         % carrier [Hz]                 % Table 2
P.rf.Gt_dBi      = 45;           % Tx antenna gain              % Table 2
P.rf.Gr_dBi      = 45;           % Rx antenna gain              % Table 2
P.rf.noise_dBm   = -85;          % RF noise power sigma_m^2     % Table 2
P.rf.m           = 2;            % Nakagami-m                   % Table 2 (2, 3)
P.rf.att_mode    = 'paper';      % 'paper' (Table 2 values) or 'itu' (ITU-R corrected)
P.rf.misc_loss_dB = 17;          % noise figure + implementation loss [dB] % ASSUMED (not in paper): calibration
P.rf.subcarrier_Hz = 15e3;       % symbol rate / subcarrier spacing for Doppler (Eq. 69-70) % ASSUMED (not in paper)

%% ---------------- UAV mobility (Sec. 3.2, Eq. 22-23) ----------------
P.mob.omega2_sv  = 0;            % UAV velocity variance [m^2/s^2] % Table 2 (0-50); 0 = hovering
P.mob.omega2_Dv  = 0;            % destination velocity variance   % Table 2 (Fig. 11 uses 10)
P.mob.tau        = 0.1;          % time interval in Eq. 22-23 [s]  % ASSUMED (not in paper)

%% ---------------- Relay selection (Sec. 3.5.2) ----------------
P.relay.psi_th_dB = 10;          % SNR threshold                % Table 2
P.relay.k_adapt   = 0.5;         % mobility factor k (Eq. 71)    % Table 2
P.relay.v_ref2    = 10;          % reference velocity variance   % ASSUMED (not in paper): brief Sec. 6.8
P.relay.omega2_adapt = 10;       % velocity variance used by mode 1 in Fig. 27 % ASSUMED (not in paper)
P.relay.slot_s    = 1e-3;        % transmission time per hop t (Eq. 81, 84) [s] % ASSUMED (not in paper)
P.relay.w_psi     = 0.5;         % multi-objective weight omega_Psi (Eq. 84) % ASSUMED (not in paper): brief Sec. 6.8
P.relay.w_E       = 0.3;         % multi-objective weight omega_E           % ASSUMED (not in paper): brief Sec. 6.8
P.relay.w_D       = 0.2;         % multi-objective weight omega_D           % ASSUMED (not in paper): brief Sec. 6.8
P.relay.psi_ref   = 10;          % Psi_ref (linear, = psi_th) (Eq. 84)      % ASSUMED (not in paper)
P.relay.E_ref     = 0.1;         % E_ref [J] (Eq. 84)                       % ASSUMED (not in paper)
P.relay.D_ref     = 1e-3;        % D_ref [s] (Eq. 84)                       % ASSUMED (not in paper)

%% ---------------- Energy (Eq. 81, 91, 94) ----------------
P.energy.B_Hz    = 1e9;          % bandwidth to turn C [b/s/Hz] into bits/s % ASSUMED (not in paper)
P.energy.P_circ_W = 1;           % circuit power per transceiver pair [W]    % ASSUMED (not in paper)
P.energy.kappa_h = 100/500^2;    % hover coefficient, W_hover = kappa_h*H^2 (100 W at 500 m) % ASSUMED (not in paper): brief Sec. 6.8

%% ---------------- Modulation / BER (Eq. 97-99) ----------------
P.mod.ber_form   = 'paper';      % 'paper' (Eq. 97/99) or 'standard'
P.mod.list       = {'QPSK','16-QAM','D-QPSK','pi/4-DQPSK'};
P.mod.hybrid     = 'QPSK';       % modulation for single-curve BER figures % ASSUMED (not in paper)
end
