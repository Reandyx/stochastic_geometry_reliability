function plot_geometry_occupancy()
% PLOT_GEOMETRY_OCCUPANCY
%
% Block D:
% Geometry-validity occupancy visualization
%
% Constructs:
% - occupancy landscapes
% - transition corridors
% - catastrophic instability maps
% - feasibility geometry fields
%
% Uses:
% results/final/geometry_occupancy.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK D — OCCUPANCY VISUALIZATION\n');
fprintf('=====================================\n');

% =====================================
% LOAD OCCUPANCY STRUCTURE
% =====================================

S = load('results/final/geometry_occupancy.mat');

O = S.occupancy;

GG = O.GG;
TT = O.TT;

density_map = O.density_map;

transition_map = O.transition_map;

transition_corridor = O.transition_corridor;

error_map = O.error_map;

feasibility_map = O.feasibility_map;

catastrophic_map = O.catastrophic_map;

instability_field = O.instability_field;

dense_regions = O.dense_regions;

instability_regions = O.instability_regions;

% =====================================
% FIGURE SETTINGS
% =====================================

set(groot,'defaultAxesFontSize',12);

% =====================================
% FIGURE 1
% OCCUPANCY DENSITY FIELD
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    density_map);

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

title('Geometry Occupancy Density Field');

colorbar;

grid on;

% =====================================
% FIGURE 2
% TRANSITION CORRIDOR FIELD
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    transition_corridor);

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

title('Geometry-Validity Transition Corridor');

colorbar;

grid on;

% =====================================
% FIGURE 3
% VALIDITY DEGRADATION LANDSCAPE
% =====================================

figure;

surf( ...
    GG, ...
    TT, ...
    error_map, ...
    'EdgeColor', 'none');

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('FORM relative error');

title('Validity Degradation Landscape');

colorbar;

view(45,30);

grid on;

% =====================================
% FIGURE 4
% FEASIBILITY LANDSCAPE
% =====================================

figure;

surf( ...
    GG, ...
    TT, ...
    feasibility_map, ...
    'EdgeColor', 'none');

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('Feasibility index');

title('Rare-Event Feasibility Landscape');

colorbar;

view(45,30);

grid on;

% =====================================
% FIGURE 5
% CATASTROPHIC OCCUPANCY MAP
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    catastrophic_map);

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

title('Catastrophic Instability Occupancy');

colorbar;

grid on;

% =====================================
% FIGURE 6
% INSTABILITY FIELD
% =====================================

figure;

surf( ...
    GG, ...
    TT, ...
    instability_field, ...
    'EdgeColor', 'none');

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('Instability intensity');

title('Geometry Instability Field');

colorbar;

view(45,30);

grid on;

% =====================================
% FIGURE 7
% DENSE OCCUPANCY REGIONS
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    dense_regions);

axis xy;

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Dense Geometry Occupancy Regions');

colorbar;

grid on;

% =====================================
% FIGURE 8
% SPARSE INSTABILITY REGIONS
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    instability_regions);

axis xy;

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Sparse Instability Occupancy Regions');

colorbar;

grid on;

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('OCCUPANCY VISUALIZATION COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated figures:\n');

fprintf('  1 - Occupancy density field\n');
fprintf('  2 - Transition corridor field\n');
fprintf('  3 - Validity degradation landscape\n');
fprintf('  4 - Feasibility landscape\n');
fprintf('  5 - Catastrophic occupancy\n');
fprintf('  6 - Instability field\n');
fprintf('  7 - Dense occupancy regions\n');
fprintf('  8 - Sparse instability regions\n');

end