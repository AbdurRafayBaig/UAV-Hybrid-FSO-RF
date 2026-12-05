function write_csv(file, header, data)
%WRITE_CSV  Write a numeric matrix with a header row to a CSV file.
%
%   WRITE_CSV(file, header, data)
%     header  1 x ncol cell array of column names
%     data    nrow x ncol numeric matrix (NaN is written as empty)
%   Plain fprintf, so it behaves the same in MATLAB and GNU Octave.

if numel(header) ~= size(data, 2)
    error('write_csv:size', 'Header has %d names but data has %d columns.', ...
          numel(header), size(data, 2));
end
fid = fopen(file, 'w');
if fid < 0
    error('write_csv:open', 'Cannot open "%s" for writing.', file);
end
cleanup = onCleanup(@() fclose(fid));
hdr = strrep(header, ',', ';');
fprintf(fid, '%s\n', strjoin(hdr, ','));
for r = 1:size(data, 1)
    row = cell(1, size(data, 2));
    for c = 1:size(data, 2)
        if isnan(data(r, c))
            row{c} = '';
        else
            row{c} = sprintf('%.6g', data(r, c));
        end
    end
    fprintf(fid, '%s\n', strjoin(row, ','));
end
end
