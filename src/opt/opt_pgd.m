function R = opt_pgd(S, P, k, slipt, seed, beta_Om)
%OPT_PGD  Projected gradient ascent on altitude and power (Eq. 104-110).
%
%   R = OPT_PGD(S, P, k, slipt, seed, beta_Om)
%   u_{k+1} = Proj_[0,1]( u_k + a_k grad f(u_k) ),  a_k = alpha0 / (k + beta_Omega)
%   from a random start (seed), relay mode k fixed. Same output fields as opt_swarm.

rng_state = rand('state'); %#ok<RAND>
rand('state', seed); %#ok<RAND>
lb = [P.opt.H_range(1), P.opt.p_range(1)];
ub = [P.opt.H_range(2), P.opt.p_range(2)];
tox = @(u) lb + u .* (ub - lb);
fun = @(u) opt_eval(S, P, repmat(lb, size(u, 1), 1) + u .* repmat(ub - lb, size(u, 1), 1), k, slipt);
K = P.opt.n_iter;
u = rand(1, 2);
fb = fun(u); ub_ = u;
hist_f = zeros(K + 1, 1); hist_l = hist_f;
[~, hist_l(1)] = opt_eval(S, P, tox(ub_), k, slipt);
hist_f(1) = fb;
for it = 1:K
    a = P.opt.alpha0 / (it + beta_Om);
    u = min(max(u + a * opt_grad(fun, u), 0), 1);
    f = fun(u);
    if f > fb, fb = f; ub_ = u; end
    hist_f(it + 1) = fb;
    [~, hist_l(it + 1)] = opt_eval(S, P, tox(ub_), k, slipt);
end
R.x = tox(ub_);
R.mode = k;
[R.f, R.logPout, R.ee] = opt_eval(S, P, R.x, k, slipt);
R.hist_f = hist_f;
R.hist_logPout = hist_l;
R.n_eval = 5 * K + 1;
rand('state', rng_state); %#ok<RAND>
end
