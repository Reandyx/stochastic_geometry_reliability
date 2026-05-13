% =========================================================
% FILE:
% registry/build_script_registry.m
%
% PURPOSE:
% Automatic computational registry generator
% for the generalized geometry-reliability framework.
%
% UPDATED FOR:
% - Block H stochastic dynamics architecture
% - dynamic transport systems
% - metastable basin organization
% - entropy / regime analysis
%
% Generates:
% - script_registry.xlsx
% - script_registry.csv
% - script_registry.mat
%
% =========================================================

function registry = build_script_registry()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('MASTER SCRIPT REGISTRY GENERATOR\n');
fprintf('=====================================\n');

% =========================================================
% ROOT DIRECTORY
% =========================================================

root_dir = pwd;

% =========================================================
% OUTPUT DIRECTORY
% =========================================================

if ~exist('registry','dir')
    mkdir('registry');
end

% =========================================================
% FIND ALL MATLAB FILES
% =========================================================

fprintf('\nScanning MATLAB files...\n');

files = dir(fullfile(root_dir,'**','*.m'));

fprintf('Files detected = %d\n',length(files));

% =========================================================
% PREALLOCATE
% =========================================================

N = length(files);

Name         = strings(N,1);
Folder       = strings(N,1);
Category     = strings(N,1);
Block        = strings(N,1);
Description  = strings(N,1);
Dependencies = strings(N,1);

% =========================================================
% PROCESS FILES
% =========================================================

fprintf('\nProcessing registry...\n');

for i = 1:N

    file = files(i);

    % -----------------------------------------------------
    % BASIC INFO
    % -----------------------------------------------------

    Name(i) = string(file.name);

    relative_folder = erase(file.folder,root_dir);

    if startsWith(relative_folder,filesep)
        relative_folder = extractAfter(relative_folder,1);
    end

    Folder(i) = string(relative_folder);

    filename = lower(file.name);

    % -----------------------------------------------------
    % CATEGORY
    % -----------------------------------------------------

    if contains(relative_folder,'core')

        Category(i) = "Core";

    elseif contains(relative_folder,'methods')

        Category(i) = "Reliability Method";

    elseif contains(relative_folder,'geometry')

        Category(i) = "Geometry Descriptor";

    elseif contains(relative_folder,'experiments')

        Category(i) = "Experimental Pipeline";

    elseif contains(relative_folder,'visualization')

        Category(i) = "Visualization";

    elseif contains(relative_folder,'probabilistic')

        Category(i) = "Probabilistic";

    elseif contains(relative_folder,'problems')

        Category(i) = "Problem Definition";

    elseif contains(relative_folder,'utils')

        Category(i) = "Utility";

    elseif contains(relative_folder,'tests')

        Category(i) = "Validation/Test";

    elseif contains(relative_folder,'stochastic')

        Category(i) = "Stochastic Dynamics";

    elseif contains(relative_folder,'transport')

        Category(i) = "Transport Dynamics";

    elseif contains(relative_folder,'basins')

        Category(i) = "Metastable Basin Analysis";

    elseif contains(relative_folder,'collapse')

        Category(i) = "Collapse Dynamics";

    elseif contains(relative_folder,'atlas')

        Category(i) = "Dynamic Atlas";

    elseif contains(relative_folder,'registry')

        Category(i) = "Registry Infrastructure";

    else

        Category(i) = "Other";

    end

    % -----------------------------------------------------
    % BLOCK INFERENCE
    % -----------------------------------------------------

    if contains(filename,'curvature') || ...
       contains(filename,'gamma')

        Block(i) = "A/B";

    elseif contains(filename,'topology') || ...
           contains(filename,'occupancy')

        Block(i) = "C/D";

    elseif contains(filename,'trajectory') || ...
           contains(filename,'migration')

        Block(i) = "E";

    elseif contains(filename,'hd') || ...
           contains(filename,'rare') || ...
           contains(filename,'instability')

        Block(i) = "F";

    elseif contains(filename,'atlas') || ...
           contains(filename,'collapse') || ...
           contains(filename,'scaling')

        Block(i) = "G";

    elseif contains(filename,'stochastic') || ...
           contains(filename,'descriptor') || ...
           contains(filename,'basin') || ...
           contains(filename,'transport') || ...
           contains(filename,'entropy') || ...
           contains(filename,'regime') || ...
           contains(filename,'hysteretic') || ...
           contains(filename,'memory') || ...
           contains(filename,'attractor')

        Block(i) = "H";

    else

        Block(i) = "-";

    end

    % -----------------------------------------------------
    % DESCRIPTION
    % -----------------------------------------------------

    Description(i) = infer_description(filename);

    % -----------------------------------------------------
    % DEPENDENCY EXTRACTION
    % -----------------------------------------------------

    try

        filepath = fullfile(file.folder,file.name);

        txt = fileread(filepath);

        dep = extract_dependencies(txt);

        Dependencies(i) = dep;

    catch

        Dependencies(i) = "";

    end

end

% =========================================================
% BUILD TABLE
% =========================================================

registry = table( ...
    Name, ...
    Folder, ...
    Category, ...
    Block, ...
    Description, ...
    Dependencies);

% =========================================================
% SORT TABLE
% =========================================================

registry = sortrows(registry,["Block","Category","Name"]);

% =========================================================
% SAVE OUTPUTS
% =========================================================

fprintf('\nSaving registry...\n');

save('registry/script_registry.mat','registry');

writetable( ...
    registry, ...
    'registry/script_registry.csv');

writetable( ...
    registry, ...
    'registry/script_registry.xlsx');

% =========================================================
% SUMMARY
% =========================================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('SCRIPT REGISTRY COMPLETE\n');
fprintf('=====================================\n');

fprintf('Total scripts = %d\n',height(registry));

fprintf('\nCategories:\n');

disp(groupcounts(registry.Category));

fprintf('\nBlocks:\n');

disp(groupcounts(registry.Block));

fprintf('\nSaved:\n');

fprintf('registry/script_registry.mat\n');
fprintf('registry/script_registry.csv\n');
fprintf('registry/script_registry.xlsx\n');

end

% =========================================================
% DESCRIPTION INFERENCE
% =========================================================

function desc = infer_description(filename)

filename = lower(filename);

if contains(filename,'run_form')

    desc = "FORM reliability analysis";

elseif contains(filename,'run_sorm')

    desc = "SORM reliability analysis";

elseif contains(filename,'run_mcs')

    desc = "Monte Carlo simulation";

elseif contains(filename,'run_is')

    desc = "Importance sampling analysis";

elseif contains(filename,'curvature')

    desc = "Curvature geometry analysis";

elseif contains(filename,'topology')

    desc = "Topology fragmentation analysis";

elseif contains(filename,'occupancy')

    desc = "Occupancy geometry analysis";

elseif contains(filename,'trajectory')

    desc = "Dynamic geometry trajectory analysis";

elseif contains(filename,'transition')

    desc = "Transition and migration analysis";

elseif contains(filename,'collapse')

    desc = "Collapse dynamics and transport analysis";

elseif contains(filename,'atlas')

    desc = "Dynamic geometry atlas generation";

elseif contains(filename,'instability')

    desc = "Instability organization analysis";

elseif contains(filename,'stochastic')

    desc = "Stochastic descriptor-space dynamics";

elseif contains(filename,'transport')

    desc = "Descriptor-space transport evolution";

elseif contains(filename,'basin')

    desc = "Metastable basin organization";

elseif contains(filename,'attractor')

    desc = "Competing attractor evolution";

elseif contains(filename,'entropy')

    desc = "Transition entropy analysis";

elseif contains(filename,'regime')

    desc = "Probabilistic regime capture analysis";

elseif contains(filename,'memory')

    desc = "Instability memory dynamics";

elseif contains(filename,'hysteretic')

    desc = "Hysteretic descriptor evolution";

elseif contains(filename,'rare')

    desc = "Rare-event instability forcing";

elseif contains(filename,'descriptor')

    desc = "Descriptor evolution dynamics";

elseif contains(filename,'scaling')

    desc = "Scaling-law extraction";

elseif contains(filename,'plot')

    desc = "Visualization and plotting";

elseif contains(filename,'test')

    desc = "Validation and testing";

elseif contains(filename,'problem')

    desc = "Problem definition";

else

    desc = "General computational module";

end

end

% =========================================================
% DEPENDENCY EXTRACTION
% =========================================================

function dep_string = extract_dependencies(txt)

pattern = '(?<=[^\.\w])([a-zA-Z]\w*)\s*\(';

tokens = regexp(txt,pattern,'tokens');

if isempty(tokens)

    dep_string = "";

    return;

end

tokens = string([tokens{:}]);

% =========================================================
% REMOVE COMMON MATLAB FUNCTIONS
% =========================================================

ignore = [ ...
    "if","for","while","switch", ...
    "zeros","ones","size","length","fprintf", ...
    "plot","surf","scatter","scatter3", ...
    "mean","sum","exp","log","sqrt", ...
    "save","load","table","disp","title", ...
    "xlabel","ylabel","zlabel","legend", ...
    "subplot","hold","grid","colorbar", ...
    "imagesc","histogram","bar","unique", ...
    "rand","randn","linspace","meshgrid", ...
    "clc","close","figure","gca","axis"];

tokens = setdiff(unique(tokens),ignore);

if isempty(tokens)

    dep_string = "";

else

    dep_string = strjoin(tokens,", ");

end

end