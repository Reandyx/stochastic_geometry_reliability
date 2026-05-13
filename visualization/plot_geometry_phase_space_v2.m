function plot_geometry_phase_space_v2()
% PLOT_GEOMETRY_PHASE_SPACE_V2
%
% Block C:
% Geometry-validity phase-space preparation
%
% Constructs:
% - geometry occupancy maps
% - validity landscapes
% - regime organization plots
% - multi-scale geometry structure

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — GEOMETRY PHASE SPACE\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATABASE
% =====================================

S = load('results/final/geometryDB_v2.mat');

geometryDB = S.geometryDB;

% =====================================
% EXTRACT VARIABLES
% =====================================

gamma = [geometryDB.gamma_max];

topology = [geometryDB.topology_index];

form_error = [geometryDB.form_error];

sorm_error = [geometryDB.sorm_error];

beta = [geometryDB.beta];

condH = [geometryDB.cond_H];

iterations = [geometryDB.iterations];

regime_id = [geometryDB.regime_id];

feasibility = [geometryDB.feasibility_index];

capture_ratio = [geometryDB.capture_ratio];

% =====================================
% CLEAN TOPOLOGY
% =====================================

topology(isnan(topology)) = 0;

% =====================================
% COLORS
% =====================================

colors = lines(4);

% =====================================
% FIGURE 1
% MASTER PHASE MAP
% =====================================

figure;

hold on;

for r = 1:4

    idx = regime_id == r;

    scatter3( ...
        gamma(idx), ...
        topology(idx), ...
        form_error(idx), ...
        90, ...
        colors(r,:), ...
        'filled');

end

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('FORM relative error');

title('Geometry-Validity Phase Space');

legend( ...
    'Asymptotic', ...
    'Curvature dominated', ...
    'Topology dominated', ...
    'Catastrophic', ...
    'Location', 'best');

grid on;

view(45,30);

% =====================================
% FIGURE 2
% OCCUPANCY MAP
% =====================================

figure;

scatter( ...
    gamma, ...
    topology, ...
    100, ...
    form_error, ...
    'filled');

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Geometry Occupancy Map');

colorbar;

grid on;

% =====================================
% FIGURE 3
% FEASIBILITY LANDSCAPE
% =====================================

figure;

scatter3( ...
    beta, ...
    gamma, ...
    feasibility, ...
    100, ...
    topology, ...
    'filled');

xlabel('\beta');

ylabel('\gamma_{max}');

zlabel('Feasibility index');

title('Rare-Event Geometry Landscape');

colorbar;

grid on;

view(45,30);

% =====================================
% FIGURE 4
% CONDITIONING LANDSCAPE
% =====================================

figure;

scatter3( ...
    condH, ...
    gamma, ...
    iterations, ...
    100, ...
    regime_id, ...
    'filled');

xlabel('cond(H)');

ylabel('\gamma_{max}');

zlabel('FORM iterations');

title('Conditioning-Geometry Landscape');

colorbar;

grid on;

view(45,30);

% =====================================
% FIGURE 5
% TOPOLOGY COMPLETENESS MAP
% =====================================

figure;

scatter3( ...
    topology, ...
    gamma, ...
    capture_ratio, ...
    100, ...
    regime_id, ...
    'filled');

xlabel('Topology index');

ylabel('\gamma_{max}');

zlabel('Capture ratio');

title('Topology-Completeness Structure');

colorbar;

grid on;

view(45,30);

% =====================================
% FIGURE 6
% SORM STRUCTURE
% =====================================

figure;

scatter3( ...
    gamma, ...
    topology, ...
    sorm_error, ...
    100, ...
    regime_id, ...
    'filled');

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('SORM relative error');

title('SORM Geometry Structure');

colorbar;

grid on;

view(45,30);

fprintf('\n');
fprintf('=====================================\n');
fprintf('PHASE SPACE COMPLETE\n');
fprintf('=====================================\n');

end