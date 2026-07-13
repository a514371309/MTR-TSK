function [X, Y, inputNames, targetNames] = load_numeric_arff(filename, numTargets)
%LOAD_NUMERIC_ARFF Read a dense, numeric ARFF multi-target regression file.
if nargin < 2, numTargets = 2; end
text = fileread(filename);
lines = regexp(text, '\r\n|\n|\r', 'split');
attributeNames = {};
attributeValues = {};
dataStart = 0;
for i = 1:numel(lines)
    line = strtrim(lines{i});
    if strncmpi(line, '@attribute', 10)
        definition = strtrim(line(11:end));
        if startsWith(definition,'''') || startsWith(definition,'"')
            quote = definition(1);
            closing = find(definition(2:end) == quote, 1, 'first') + 1;
            name = definition(2:closing-1);
            typeDefinition = strtrim(definition(closing+1:end));
        else
            name = regexp(definition, '^\S+', 'match', 'once');
            typeDefinition = strtrim(definition(numel(name)+1:end));
        end
        attributeNames{end+1} = name; %#ok<AGROW>
        if startsWith(typeDefinition,'{') && endsWith(typeDefinition,'}')
            attributeValues{end+1} = strtrim(strsplit(typeDefinition(2:end-1),',')); %#ok<AGROW>
        else
            attributeValues{end+1} = {}; %#ok<AGROW>
        end
    elseif strcmpi(line, '@data')
        dataStart = i+1;
        break;
    end
end
assert(dataStart > 0 && numel(attributeNames) > numTargets, ...
    'Invalid ARFF header in %s.', filename);

rows = {};
for i = dataStart:numel(lines)
    line = strtrim(lines{i});
    if isempty(line) || startsWith(line,'%'), continue; end
    fields = strsplit(line, ',');
    assert(numel(fields) == numel(attributeNames), ...
        'ARFF row %d has %d values; expected %d.', i, numel(fields), numel(attributeNames));
    row = nan(1,numel(fields));
    for j = 1:numel(fields)
        value = strtrim(fields{j});
        if strcmp(value,'?'), continue; end
        if isempty(attributeValues{j})
            row(j) = str2double(value);
        else
            category = find(strcmp(attributeValues{j},value),1);
            assert(~isempty(category), 'Unknown value %s for attribute %s.', ...
                value, attributeNames{j});
            row(j) = category;
        end
    end
    rows{end+1,1} = row; %#ok<AGROW>
end
values = vertcat(rows{:});
split = size(values,2)-numTargets;
% Targets cannot be inferred safely, so discard only rows with missing
% targets. Impute missing inputs by the column median (mode-like for binary
% dummy attributes) instead of discarding most of sparse public datasets.
valid = all(isfinite(values(:,split+1:end)),2);
if any(~valid), warning('Removed %d ARFF rows with missing targets.',sum(~valid)); end
values = values(valid,:);
for j = 1:split
    missing = ~isfinite(values(:,j));
    if any(missing)
        replacement = median(values(~missing,j),'omitnan');
        if isempty(replacement) || ~isfinite(replacement), replacement = 0; end
        values(missing,j) = replacement;
    end
end
X = values(:,1:split);
Y = values(:,split+1:end);
inputNames = attributeNames(1:split);
targetNames = attributeNames(split+1:end);
end
