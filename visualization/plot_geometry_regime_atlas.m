function plot_geometry_regime_atlas()
% PLOT_GEOMETRY_REGIME_ATLAS
%
% Block D:
% Unified geometry-validity atlas
%
% Constructs:
% - regime dominance maps
% - transition structures
% - instability islands
% - unified geometry-validity atlas
%
% Uses:
% results/final/geometry_regime_envelopes.mat
% results/final/geometry_occupancy.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK D — GEOMETRY REGIME ATLAS\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S1 = load( ...
    'results/final/geometry_regime_envelopes.mat');

S2 = load( ...
    'results/final/geometry_occupancy.mat');

E = S1.envelopes;

O = S2.occupancy;

GG = O.GG;
TT = O.TT;

% =====================================
% EXTRACT FIELDS
% =====================================

density_map = O.density_map;

transition_corridor = O.transition_corridor;

catastrophic_map = O.catastrophic_map;

feasibility_map = O.feasibility_map;

instability_field = O.instability_field;

dominance_map = E.dominance_map;

dominance_strength = E.dominance_strength;

fuzzy_transition = E.fuzzy_transition;

instability_intersection = ...
    E.instability_intersection;

% =====================================
% REGIME LABELS
% =====================================

regime_names = { ...
    'Asymptotic Basin', ...
    'Curvature Corridor', ...
    'Topology Fragmentation', ...
    'Catastrophic Instability'};

% =====================================
% FIGURE SETTINGS
% =====================================

set(groot,'defaultAxesFontSize',12);

% =====================================
% FIGURE 1
% REGIME DOMINANCE MAP
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    dominance_map);

axis xy;

hold on;

contour( ...
    GG, TT, ...
    density_map, ...
    8, ...
    'k', ...
    'LineWidth', 1);

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Geometry-Regime Dominance Map');

colormap(lines(4));

cb = colorbar;

cb.Ticks = [1 2 3 4];

cb.TickLabels = regime_names;

grid on;

% =====================================
% FIGURE 2
% FUZZY TRANSITION STRUCTURE
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    double(fuzzy_transition));

axis xy;

hold on;

contour( ...
    GG, TT, ...
    transition_corridor, ...
    10, ...
    'k', ...
    'LineWidth', 1);

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Fuzzy Geometry Transition Structure');

colorbar;

grid on;

% =====================================
% FIGURE 3
% INSTABILITY ISLANDS
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    instability_intersection);

axis xy;

hold on;

contour( ...
    GG, TT, ...
    catastrophic_map, ...
    8, ...
    'k', ...
    'LineWidth', 1);

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Sparse Catastrophic Instability Islands');

colorbar;

grid on;

% =====================================
% FIGURE 4
% UNIFIED GEOMETRY-VALIDITY ATLAS
% =====================================

figure;

surf( ...
    GG, ...
    TT, ...
    dominance_strength, ...
    feasibility_map, ...
    'EdgeColor', 'none');

hold on;

% ---------------------------------
% Transition corridor overlay
% ---------------------------------

contour3( ...
    GG, TT, ...
    transition_corridor, ...
    10, ...
    'k', ...
    'LineWidth', 1);

% ---------------------------------
% Instability overlay
% ---------------------------------

mesh( ...
    GG, ...
    TT, ...
    instability_field, ...
    'EdgeColor', 'r', ...
    'FaceAlpha', 0);

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('Dominance strength');

title('Unified Geometry-Validity Atlas');

colorbar;

view(45,30);

grid on;

% =====================================
% FIGURE 5
% FEASIBILITY-DOMINANCE STRUCTURE
% =====================================

figure;

surf( ...
    GG, ...
    TT, ...
    feasibility_map, ...
    dominance_map, ...
    'EdgeColor', 'none');

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('Feasibility index');

title('Rare-Event Feasibility-Regime Structure');

colorbar;

view(45,30);

grid on;

% =====================================
% FIGURE 6
% TRANSITION-TO-INSTABILITY EVOLUTION
% =====================================

figure;

combined_field = ...
    transition_corridor + ...
    instability_field;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    combined_field);

axis xy;

hold on;

contour( ...
    GG, TT, ...
    combined_field, ...
    12, ...
    'k', ...
    'LineWidth', 1);

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Transition-to-Instability Evolution');

colorbar;

grid on;

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('GEOMETRY ATLAS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated figures:\n');

fprintf('  1 - Regime dominance map\n');
fprintf('  2 - Fuzzy transition structure\n');
fprintf('  3 - Instability islands\n');
fprintf('  4 - Unified geometry-validity atlas\n');
fprintf('  5 - Feasibility-regime structure\n');
fprintf('  6 - Transition-instability evolution\n');

end