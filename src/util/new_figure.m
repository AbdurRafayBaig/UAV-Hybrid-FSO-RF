function [fig, ax] = new_figure()
%NEW_FIGURE  Invisible figure with one axes, same size for every paper figure.
fig = figure('Visible', 'off', 'Position', [100 100 640 500], 'Color', 'w');
ax = axes('Parent', fig);
set(ax, 'FontSize', 11);
end
