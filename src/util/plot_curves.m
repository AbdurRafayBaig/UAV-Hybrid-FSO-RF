function h = plot_curves(ax, x, Y, labels, xmc, Ymc, Nmc, opts)
%PLOT_CURVES  Analytical curves (lines + markers) with Monte-Carlo markers.
%
%   h = PLOT_CURVES(ax, x, Y, labels, xmc, Ymc, Nmc, opts)
%     x, Y     analytical abscissa (1 x n) and curves (k x n)
%     labels   1 x k cell of legend entries
%     xmc,Ymc  Monte-Carlo abscissa and values (k x nmc), [] for none
%     Nmc      Monte-Carlo sample size (MC points are drawn only where
%              Ymc * Nmc >= opts.min_events, i.e. statistically meaningful)
%     opts     .log (true: logarithmic y axis), .floor (clip value for log
%              plots), .min_events (default 10), .legend_loc (default
%              'southwest'), .mc_all (true: draw every non-NaN MC point)
%
%   Logarithmic y axes are drawn as log10(y) on a linear axis with tick
%   labels 10^{k}. This looks identical to a log axis but works in every
%   graphics backend: Octave's gnuplot backend drops ticks and grid lines
%   below ~1e-12, while our outage curves go down to 1e-40. (The .fig files
%   therefore hold log10 values; the CSV files hold the plain values.)
%   Curves clipped at opts.floor get a note on the plot.
%   Colours/markers follow the paper's figures.

if nargin < 8, opts = struct(); end
if ~isfield(opts, 'log'), opts.log = true; end
if ~isfield(opts, 'floor'), opts.floor = 1e-40; end
if ~isfield(opts, 'min_events'), opts.min_events = 10; end
if ~isfield(opts, 'legend_loc'), opts.legend_loc = 'southwest'; end
if ~isfield(opts, 'mc_all'), opts.mc_all = false; end
if ~isfield(opts, 'styles'), opts.styles = {}; end    % per-curve line style, e.g. {'--', ':'} (overlapping curves)
[col, mk] = paper_style();
hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
k = size(Y, 1);
h = zeros(1, k);
step = max(1, round(numel(x) / 7));
if opts.log
    tf = @(v) log10(max(v, opts.floor));
else
    tf = @(v) v;
end
for i = k:-1:1                      % reverse order: the first curve is drawn on top
    c = col(mod(i - 1, size(col, 1)) + 1, :);
    m = mk{mod(i - 1, numel(mk)) + 1};
    y = tf(Y(i, :));
    ls = '-';
    if i <= numel(opts.styles) && ~isempty(opts.styles{i}), ls = opts.styles{i}; end
    plot(ax, x, y, ls, 'Color', c, 'LineWidth', 1.6 + 0.8 * ~strcmp(ls, '-'));
    plot(ax, x(1:step:end), y(1:step:end), m, 'Color', c, 'MarkerFaceColor', c, ...
         'MarkerSize', 6, 'LineStyle', 'none');
    % legend handle carrying both the line and the marker style
    h(i) = plot(ax, NaN, NaN, [ls m], 'Color', c, 'MarkerFaceColor', c, ...
                'MarkerSize', 6, 'LineWidth', 1.6);
    if ~isempty(Ymc)
        if opts.mc_all
            ok = ~isnan(Ymc(i, :));
        else
            ok = Ymc(i, :) * Nmc >= opts.min_events;
        end
        if any(ok)
            plot(ax, xmc(ok), tf(Ymc(i, ok)), 'kx', 'MarkerSize', 8, 'LineWidth', 1.2);
        end
    end
end
if opts.log
    % at most ~10 labelled decades so the tick labels never overlap
    yv = Y(:); yv = yv(isfinite(yv) & yv > 0);
    if isempty(yv), yv = 1; end
    lo = floor(log10(max(min(yv), opts.floor)));
    hi = max(0, ceil(log10(max(yv))));
    if hi <= lo, lo = hi - 1; end
    stp = max(1, ceil((hi - lo) / 10));
    lo = hi - stp * ceil((hi - lo) / stp);          % ticks end exactly at both limits
    tk = lo:stp:hi;
    lbl = arrayfun(@(e) sprintf('10^{%d}', e), tk, 'UniformOutput', false);
    set(ax, 'YLim', [lo hi], 'YTick', tk, 'YTickLabel', lbl, 'YMinorTick', 'off');
    if any(Y(:) <= opts.floor)
        xl = [min(x) max(x)];
        text(ax, xl(2), lo + 0.03 * (hi - lo), sprintf('curves clipped at %.0e  ', opts.floor), ...
             'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'FontSize', 8);
    end
end
% legend entries: one line per curve, plus one for the MC markers
if ~isempty(Ymc)
    hm = plot(ax, NaN, NaN, 'kx', 'MarkerSize', 8, 'LineWidth', 1.2);
    legend(ax, [h hm], [labels {'Monte-Carlo'}], 'Location', opts.legend_loc);
else
    legend(ax, h, labels, 'Location', opts.legend_loc);
end
end

function [col, mk] = paper_style()
col = [0.122 0.467 0.706;     % blue
       1.000 0.498 0.055;     % orange
       0.173 0.627 0.173;     % green
       0.839 0.153 0.157;     % red
       0.580 0.404 0.741;     % purple
       0.549 0.337 0.294];    % brown
mk = {'o', 'd', 's', '^', 'v', 'p'};
end
