function fig22_outage_energy(P)
%FIG22_OUTAGE_ENERGY  Paper Fig. 22: outage and energy use across relay setups (energy-efficient mode 3).
%
%   (a) fig22_outage_energy: outage vs transmit power, as in the paper.
%   (b) fig22b_outage_vs_energy: outage at 0 dBm vs the energy one
%       transmission slot costs the whole relay set, sum_g E_g (Eq. 81,
%       hover power included), which makes the outage/energy trade-off explicit.
if nargin < 1, P = default_params(); end
o = fig_mode_vs_power('fig22_outage_energy', 'energy', 'Energy-Efficient Relay UAV Selection', P);
i0 = find(o.P_dBm == 0, 1);
nc = numel(o.cfgs);
Etot = zeros(1, nc); Pout = zeros(1, nc);
for i = 1:nc
    Pc = P;
    Pc.geo.D_sd = 1000 * o.cfgs{i}.M;
    E = path_costs(o.cfgs{i}, Pc, 1e-3);
    Etot(i) = sum(E);
    Pout(i) = max(o.Yan(i, i0), P.sim.outage_floor);
end
[fig, ax] = new_figure();
hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
col = lines(nc);
mk = {'o', 'd', 's', '^', 'v'};
h = zeros(1, nc);
for i = 1:nc
    h(i) = plot(ax, Etot(i), log10(Pout(i)), mk{i}, 'Color', col(i, :), ...
                    'MarkerFaceColor', col(i, :), 'MarkerSize', 9);
end
lo = floor(min(log10(Pout))) - 1; hi = max(0, ceil(max(log10(Pout))));
stp = max(1, ceil((hi - lo) / 10)); tk = hi - stp * ceil((hi - lo) / stp):stp:hi;
set(ax, 'YLim', tk([1 end]), 'YTick', tk, 'YTickLabel', arrayfun(@(e) sprintf('10^{%d}', e), tk, 'UniformOutput', false));
xl = [min(Etot) max(Etot)]; set(ax, 'XLim', xl + [-0.1 0.1] * max(diff(xl), 1e-3));
legend(ax, h, o.labels, 'Location', 'northeast');
xlabel(ax, 'Energy per transmission slot, all relays (J)');
ylabel(ax, 'Outage probability at 0 dBm');
title(ax, 'Outage vs energy use (energy-efficient selection, clear air)');
save_figure(fig, 'fig22b_outage_vs_energy', {'config', 'energy_J', 'outage_0dBm'}, ...
            [(1:nc).', Etot.', Pout.']);
close(fig);
end
