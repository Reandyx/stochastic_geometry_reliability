function plot_transition_maps()
% PLOT_TRANSITION_MAPS
%
% Block C:
% Geometry-validity transition maps

clc;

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

beta = [geometryDB.beta];

regime_id = [geometryDB.regime_id];

capture_ratio = [geometryDB.capture_ratio];

colors = lines(4);

% =====================================
% FIGURE 1
% REGIME TRANSITION MAP
% =====================================

figure;

hold on;

for r = 1:4

    idx = regime_id == r;

    scatter( ...
        gamma(idx), ...
        topology(idx), ...
        80, ...
        colors(r,:), ...
        'filled');

end

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Geometry-Validity Transition Map');

legend( ...
    'Asymptotic', ...
    'Curvature dominated', ...
    'Topology dominated', ...
    'Catastrophic', ...
    'Location', 'best');

grid on;

% =====================================
% FIGURE 2
% FRAGMENTATION TRANSITION
% =====================================

figure;

scatter( ...
    topology, ...
    capture_ratio, ...
    80, ...
    regime_id, ...
    'filled');

xlabel('Topology index');

ylabel('Capture ratio');

title('Fragmentation Transition');

colorbar;

grid on;

% =====================================
% FIGURE 3
% CURVATURE TRANSITION
% =====================================

figure;

scatter( ...
    gamma, ...
    form_error, ...
    80, ...
    regime_id, ...
    'filled');

xlabel('\gamma_{max}');

ylabel('FORM relative error');

title('Curvature Transition Structure');

colorbar;

grid on;

% =====================================
% FIGURE 4
% RARE-EVENT TRANSITIONS
% =====================================

figure;

scatter( ...
    beta, ...
    form_error, ...
    80, ...
    regime_id, ...
    'filled');

xlabel('\beta');

ylabel('FORM relative error');

title('Rare-Event Validity Transition');

colorbar;

grid on;

end