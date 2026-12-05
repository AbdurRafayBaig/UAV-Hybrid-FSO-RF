function R = opt_swarm(S, P, modes_k, slipt, prox, seed, beta_Om)
%OPT_SWARM  PSO and WRMSPO-DRS (PSO + proximal gradient + weather-adaptive step).
%
%   R = OPT_SWARM(S, P, modes_k, slipt, prox, seed, beta_Om)
%     S        opt_surface tables;  decision x = [H (m), p (dBm)]
%     modes_k  relay modes searched (indices into S.modes). One sub-swarm
%              per mode; the incumbent is the best over all of them, i.e.
%              the Dynamic Relay Selection (DRS) step of WRMSPO-DRS
%              picks the mode with the largest f_s (Eq. 116).
%     slipt    credit SLIPT power (Eq. 115)
%     prox     false: plain PSO (random initial swarm, standard update).
%              true : WRMSPO-DRS. After every PSO move each particle takes
%              one proximal-gradient step (Eq. 113, 114, 119)
%                 u <- Proj_[0,1]( (u + a_k grad f(u) + rho a_k b) / (1 + rho a_k) )
%              with b the particle's own best point (the proximal anchor)
%              and the weather-adaptive step
%                 a_k = alpha0 / (k + beta_Omega)              (Eq. 113)
%              The personal bests are then refined by P.opt.ref_steps
%              projected steps of length max(a_k, P.opt.ref_step_min) along
%              the gradient (each accepted only if f improves), so a particle that
%              ever enters a basin climbs to its top. The swarm starts from a
%              Latin-hypercube sample, and when a
%              sub-swarm has not improved for P.opt.stall_iter iterations its
%              worse half is re-scattered (restart), which keeps it from
%              locking onto one of the two altitude optima (low H: energy,
%              high H: reliability).
%     beta_Om  beta_Omega (larger in bad visibility -> more cautious steps)
%   Variables are normalised to u in [0,1]^2 (bounds P.opt.H_range, p_range).
%   R: x, mode (index), f, logPout, ee, hist_f / hist_logPout (n_iter+1 x 1,
%   incumbent after each iteration, entry 1 = initial swarm), n_eval.

rng_state = rand('state'); %#ok<RAND>
rand('state', seed); %#ok<RAND>
lb = [P.opt.H_range(1), P.opt.p_range(1)];
ub = [P.opt.H_range(2), P.opt.p_range(2)];
tox = @(u) repmat(lb, size(u, 1), 1) + u .* repmat(ub - lb, size(u, 1), 1);
np = P.opt.n_particles;
K = P.opt.n_iter;
nm = numel(modes_k);
U = cell(1, nm); V = U; PB = U; PBf = U; GB = U; GBf = zeros(1, nm); fun = U; stall = zeros(1, nm);
n_eval = 0;
for m = 1:nm
    k = modes_k(m);
    fun{m} = @(u) opt_eval(S, P, tox(u), k, slipt);
    if prox                                   % Latin hypercube start
        U{m} = [(randperm(np).' - rand(np, 1)) / np, (randperm(np).' - rand(np, 1)) / np];
    else
        U{m} = rand(np, 2);
    end
    V{m} = 0.1 * (rand(np, 2) - 0.5);
    f = fun{m}(U{m}); n_eval = n_eval + np;
    PB{m} = U{m}; PBf{m} = f;
    [GBf(m), i] = max(f); GB{m} = U{m}(i, :);
end
hist_f = zeros(K + 1, 1); hist_l = hist_f;
[hist_f(1), hist_l(1)] = incumbent(S, P, tox, GB, GBf, modes_k, slipt);
for it = 1:K
    for m = 1:nm
        r1 = rand(np, 2); r2 = rand(np, 2);
        V{m} = P.opt.pso_w * V{m} + P.opt.pso_c1 * r1 .* (PB{m} - U{m}) ...
               + P.opt.pso_c2 * r2 .* (repmat(GB{m}, np, 1) - U{m});
        V{m} = min(max(V{m}, -0.3), 0.3);
        U{m} = min(max(U{m} + V{m}, 0), 1);
        if prox
            a = P.opt.alpha0 / (it + beta_Om);
            g = opt_grad(fun{m}, U{m}); n_eval = n_eval + 4 * np;
            rho = P.opt.rho;
            U{m} = (U{m} + a * g + rho * a * PB{m}) / (1 + rho * a);
            U{m} = min(max(U{m}, 0), 1);
        end
        f = fun{m}(U{m}); n_eval = n_eval + np;
        better = f > PBf{m};
        PB{m}(better, :) = U{m}(better, :);
        PBf{m}(better) = f(better);
        if prox                                   % proximal-gradient refinement of the personal bests
            ar = max(a, P.opt.ref_step_min);
            for r = 1:P.opt.ref_steps
                gb = opt_grad(fun{m}, PB{m}); n_eval = n_eval + 4 * np;
                gn = sqrt(sum(gb.^2, 2)); gn(gn == 0) = 1;
                Pn = min(max(PB{m} + ar * gb ./ repmat(gn, 1, 2), 0), 1);   % step of length ar
                fn = fun{m}(Pn); n_eval = n_eval + np;
                up = fn > PBf{m};
                PB{m}(up, :) = Pn(up, :);
                PBf{m}(up) = fn(up);
            end
        end
        [fb, i] = max(PBf{m});
        if fb > GBf(m) + 1e-4, stall(m) = 0; else, stall(m) = stall(m) + 1; end   % idle = no real progress
        if fb > GBf(m), GBf(m) = fb; GB{m} = PB{m}(i, :); end
        if prox && stall(m) >= P.opt.stall_iter      % restart the worse half
            [~, ord] = sort(PBf{m}, 'descend');
            w = ord(ceil(np / 2) + 1:end);
            U{m}(w, :) = rand(numel(w), 2);
            V{m}(w, :) = 0;
            PB{m}(w, :) = U{m}(w, :);
            PBf{m}(w) = fun{m}(U{m}(w, :)); n_eval = n_eval + numel(w);
            stall(m) = 0;
        end
    end
    [hist_f(it + 1), hist_l(it + 1)] = incumbent(S, P, tox, GB, GBf, modes_k, slipt);
end
[R.f, mb] = max(GBf);
R.mode = modes_k(mb);
R.x = tox(GB{mb});
[~, R.logPout, R.ee] = opt_eval(S, P, R.x, R.mode, slipt);
R.hist_f = hist_f;
R.hist_logPout = hist_l;
R.n_eval = n_eval;
rand('state', rng_state); %#ok<RAND>

end

function [fi, li] = incumbent(S, P, tox, GB, GBf, modes_k, slipt)
% objective and log10 outage of the best point found so far (over all sub-swarms)
[fi, j] = max(GBf);
[~, li] = opt_eval(S, P, tox(GB{j}), modes_k(j), slipt);
end
