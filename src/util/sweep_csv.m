function [header, data] = sweep_csv(xname, x, names, Yan, xmc, Ymc)
%SWEEP_CSV  Build CSV columns: x, analytical curves, Monte-Carlo curves.
%
%   [header, data] = SWEEP_CSV(xname, x, names, Yan, xmc, Ymc)
%   Rows follow the analytical grid x. MC columns hold values only at the
%   MC abscissae (xmc must be a subset of x), NaN (empty cell) elsewhere.

x = x(:);
k = size(Yan, 1);
header = [{xname}, strcat(names, ' (analytical)')];
data = [x, Yan.'];
if ~isempty(Ymc)
    mc = NaN(numel(x), k);
    for j = 1:numel(xmc)
        r = find(abs(x - xmc(j)) < 1e-9, 1);
        if isempty(r)
            error('sweep_csv:grid', 'MC abscissa %g is not on the analytical grid.', xmc(j));
        end
        mc(r, :) = Ymc(:, j).';
    end
    header = [header, strcat(names, ' (Monte-Carlo)')];
    data = [data, mc];
end
end
