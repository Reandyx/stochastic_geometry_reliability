function plot_hd_unified_geometry_atlas()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F8 — UNIFIED HD GEOMETRY ATLAS PLOTS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
'results/blockF/high_dimensional/hd_unified_geometry_atlas.mat');

results = S.results;

N = length(results);

% =====================================
% EXTRACT
% =====================================

topology = [results.topology_index];

spectral = [results.spectral_ratio];

collapse = [results.collapse_index];

catastrophic = [results.catastrophic_index];

precursor = [results.precursor_intensity];

deformation = [results.dependence_deformation];

migration = [results.migration];

anisotropy = [results.anisotropy];

dims = [results.dim];

% =====================================
% REGIME COLORS
% =====================================

regime_id = zeros(N,1);

for i = 1:N

    r = results(i).regime;

    switch r

        case 'STABLE'
            regime_id(i) = 1;

        case 'COMPRESSED'
            regime_id(i) = 2;

        case 'PRECURSOR'
            regime_id(i) = 3;

        case 'CATASTROPHIC'
            regime_id(i) = 4;

    end

end

% =====================================
% OUTPUT
% =====================================

save_dir = ...
'results/blockF/high_dimensional/figures';

if ~exist(save_dir,'dir')

    mkdir(save_dir);

end

% =====================================
% FIGURE 1
% MAIN GEOMETRY MANIFOLD
% =====================================

figure;

scatter3( ...
    topology, ...
    log10(1 + spectral), ...
    catastrophic, ...
    140, ...
    collapse, ...
    'filled');

xlabel('Topology Index');

ylabel('log_{10}(Spectral Ratio)');

zlabel('Catastrophic Index');

title('Unified HD Geometry Manifold');

grid on;

colorbar;

saveas(gcf, ...
fullfile(save_dir, ...
'figF8_geometry_manifold.png'));

% =====================================
% FIGURE 2
% REGIME ORGANIZATION
% =====================================

figure;

gscatter( ...
    log10(1+spectral), ...
    catastrophic, ...
    regime_id);

xlabel('log_{10}(Spectral Ratio)');

ylabel('Catastrophic Index');

title('Geometry Regime Organization');

grid on;

saveas(gcf, ...
fullfile(save_dir, ...
'figF8_regime_organization.png'));

% =====================================
% FIGURE 3
% GEOMETRY TRAJECTORIES
% =====================================

figure;

hold on;

unique_dims = unique(dims);

for d = unique_dims

    idx = find(dims == d);

    [~,ord] = sort(deformation(idx));

    ii = idx(ord);

    plot3( ...
        topology(ii), ...
        deformation(ii), ...
        collapse(ii), ...
        '-o', ...
        'LineWidth',2);

end

xlabel('Topology Index');

ylabel('Dependence Deformation');

zlabel('Collapse Index');

title('Geometry Evolution Trajectories');

grid on;

saveas(gcf, ...
fullfile(save_dir, ...
'figF8_geometry_trajectories.png'));

% =====================================
% FIGURE 4
% COLLAPSE FRONTIER
% =====================================

figure;

scatter3( ...
    dims, ...
    precursor, ...
    collapse, ...
    150, ...
    catastrophic, ...
    'filled');

xlabel('Dimension');

ylabel('Precursor Intensity');

zlabel('Collapse Index');

title('Unified Collapse Surface');

grid on;

colorbar;

saveas(gcf, ...
fullfile(save_dir, ...
'figF8_collapse_surface.png'));

% =====================================
% FIGURE 5
% DEPENDENCE-INSTABILITY COUPLING
% =====================================

figure;

scatter3( ...
    deformation, ...
    migration, ...
    catastrophic, ...
    150, ...
    collapse, ...
    'filled');

xlabel('Dependence Deformation');

ylabel('Geometry Transport');

zlabel('Catastrophic Index');

title('Dependence–Instability Coupling Atlas');

grid on;

colorbar;

saveas(gcf, ...
fullfile(save_dir, ...
'figF8_dependence_instability_atlas.png'));

% =====================================
% FIGURE 6
% PHASE MAP
% =====================================

figure;

scatter( ...
    dims, ...
    collapse, ...
    180, ...
    regime_id, ...
    'filled');

xlabel('Dimension');

ylabel('Collapse Index');

title('HD Geometry Phase Map');

grid on;

colorbar;

saveas(gcf, ...
fullfile(save_dir, ...
'figF8_phase_map.png'));

% =====================================
% FIGURE 7
% COLLAPSE FRONTIER
% =====================================

figure;

hold on;

idx1 = strcmp({results.regime},'STABLE');
idx2 = strcmp({results.regime},'COMPRESSED');
idx3 = strcmp({results.regime},'PRECURSOR');
idx4 = strcmp({results.regime},'CATASTROPHIC');

scatter( ...
    collapse(idx1), ...
    catastrophic(idx1), ...
    120,'filled');

scatter( ...
    collapse(idx2), ...
    catastrophic(idx2), ...
    120,'filled');

scatter( ...
    collapse(idx3), ...
    catastrophic(idx3), ...
    120,'filled');

scatter( ...
    collapse(idx4), ...
    catastrophic(idx4), ...
    120,'filled');

xlabel('Collapse Index');

ylabel('Catastrophic Index');

title('Collapse Frontier Organization');

grid on;

legend( ...
    'Stable', ...
    'Compressed', ...
    'Precursor', ...
    'Catastrophic');

saveas(gcf, ...
fullfile(save_dir, ...
'figF8_collapse_frontier.png'));

fprintf('\n');
fprintf('=====================================\n');
fprintf('F8 PLOTS COMPLETE\n');
fprintf('=====================================\n');

end