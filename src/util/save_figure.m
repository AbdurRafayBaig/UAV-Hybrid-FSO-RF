function save_figure(fig, name, header, data)
%SAVE_FIGURE  Save a figure as PNG and .fig, and its curves as CSV, in results/.
%
%   SAVE_FIGURE(fig, name, header, data)
%     fig     figure handle
%     name    base file name, e.g. 'fig07_hybrid_ber_m2'
%     header  CSV column names; data the matching numeric matrix
%   In GNU Octave the .fig file is written with hgsave (Octave format).

root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
out = fullfile(root, 'results');
if ~exist(out, 'dir'), mkdir(out); end
base = fullfile(out, name);
set(fig, 'PaperPositionMode', 'auto');
print(fig, [base '.png'], '-dpng', '-r150');
if exist('OCTAVE_VERSION', 'builtin')
    hgsave(fig, [base '.fig']);
else
    savefig(fig, [base '.fig']);
end
write_csv([base '.csv'], header, data);
fprintf('  saved results/%s.{png,fig,csv}\n', name);
end
