function saveAllFigures(outputFolder, resolution)
    arguments
        outputFolder (1,1) string = "figures"
        resolution   (1,1) double {mustBePositive, mustBeInteger} = 300
    end

    figList = findall(groot, 'Type', 'figure');
    if isempty(figList)
        warning('saveAllFigures:NoFigures', 'No open figures found.');
        return;
    end

    if ~isfolder(outputFolder)
        mkdir(outputFolder);
    end

    usedNames = strings(0);

    for i = 1:numel(figList)
        fig = figList(i);

        % Use figure Name if set, otherwise fall back to figure Number
        cleanName = strtrim(string(fig.Name));
        if cleanName ~= ""
            baseName = regexprep(cleanName, '[^\w\-]', '_');
        elseif ~isempty(fig.Number)
            baseName = sprintf("Figure_%d", fig.Number);
        else
            baseName = sprintf("Figure_unnamed_%d", i);
        end

        % Deduplicate if multiple figures share the same Name
        fileName = baseName;
        suffix = 1;
        while ismember(fileName, usedNames)
            fileName = sprintf("%s_%d", baseName, suffix);
            suffix = suffix + 1;
        end
        usedNames(end+1) = fileName; %#ok<AGROW>

        fullPath = fullfile(outputFolder, fileName + ".png");
        exportgraphics(fig, fullPath, 'Resolution', resolution);
    end
end