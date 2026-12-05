function C = opt_compare(S, P, beta_Om, seed)
%OPT_COMPARE  Run the four Phase C methods on one response surface.
%
%   C = OPT_COMPARE(S, P, beta_Om, seed) returns a struct array (one entry
%   per method, C(i).name) with fields x, mode, f, logPout, ee, hist_logPout:
%     'WRMSPO-DRS'  PSO + proximal gradient + weather-adaptive step, one
%                   sub-swarm per relay mode (DRS), SLIPT credited
%     'PSO'         plain PSO, max-min relay selection, no SLIPT
%     'PGD'         projected gradient (Eq. 104-110), max-min, no SLIPT
%     'Fixed'       H = P.opt.H_fixed, p = 0 dBm, max-min, no SLIPT
kmm = find(strcmp(S.modes, 'maxmin'));
kdrs = find(~strcmp(S.modes, 'maxmin'));          % the paper's five modes
R = {opt_swarm(S, P, kdrs, true, true, seed, beta_Om), ...
     opt_swarm(S, P, kmm, false, false, seed, beta_Om), ...
     opt_pgd(S, P, kmm, false, seed, beta_Om)};
names = {'WRMSPO-DRS', 'PSO', 'PGD'};
for i = 1:3
    C(i).name = names{i}; %#ok<AGROW>
    C(i).x = R{i}.x; C(i).mode = S.modes{R{i}.mode}; C(i).f = R{i}.f;
    C(i).logPout = R{i}.logPout; C(i).ee = R{i}.ee; C(i).hist_logPout = R{i}.hist_logPout;
    C(i).hist_f = R{i}.hist_f; C(i).n_eval = R{i}.n_eval;
end
xf = [P.opt.H_fixed, 0];
[f, l, e] = opt_eval(S, P, xf, kmm, false);
C(4).name = 'Fixed altitude'; C(4).x = xf; C(4).mode = 'maxmin'; C(4).f = f;
C(4).logPout = l; C(4).ee = e; C(4).hist_logPout = l * ones(P.opt.n_iter + 1, 1);
C(4).hist_f = f * ones(P.opt.n_iter + 1, 1); C(4).n_eval = 1;
end
