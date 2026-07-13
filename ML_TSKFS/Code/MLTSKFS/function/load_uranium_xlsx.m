function [X, Y, wellId, meta] = load_uranium_xlsx(filename, firstChannel, lastChannel)
%LOAD_URANIUM_XLSX Read the three-well uranium logging workbook.
% The workbook layout is seven metadata columns, 1024 spectral channels,
% followed by Th(ppm), U(ppm), UGSL-2 and K(%). The paper predicts Th/U/K.

if nargin < 2, firstChannel = 134; end
if nargin < 3, lastChannel = 934; end
assert(firstChannel >= 1 && lastChannel <= 1024 && firstChannel <= lastChannel, ...
    'Channel range must be within 1:1024.');

[~, sheetNames] = xlsfinfo(filename);
assert(~isempty(sheetNames), 'No worksheets found in %s.', filename);

X = [];
Y = [];
wellId = [];
metadataColumns = 7;
for s = 1:numel(sheetNames)
    values = readmatrix(filename, 'Sheet', sheetNames{s});
    values = values(~all(isnan(values),2), :);
    assert(size(values,2) >= metadataColumns + 1024 + 4, ...
        'Sheet %s does not have the expected 1035 numeric columns.', sheetNames{s});

    % MATLAB indices: seven metadata columns, then spectrum channel 1.
    spectrumStart = metadataColumns + 1;
    channelColumns = spectrumStart + (firstChannel-1:lastChannel-1);
    targetColumns = size(values,2) + [-3, -2, 0]; % Th, U, K; skip UGSL-2
    Xi = values(:, channelColumns);
    Yi = values(:, targetColumns);
    valid = all(isfinite(Xi),2) & all(isfinite(Yi),2);
    X = [X; Xi(valid,:)]; %#ok<AGROW>
    Y = [Y; Yi(valid,:)]; %#ok<AGROW>
    wellId = [wellId; repmat(s, sum(valid), 1)]; %#ok<AGROW>
end

meta = struct('sheetNames', {sheetNames}, ...
    'channelRange', [firstChannel, lastChannel], ...
    'targetNames', {{'Th(ppm)', 'U(ppm)', 'K(%)'}});
end
