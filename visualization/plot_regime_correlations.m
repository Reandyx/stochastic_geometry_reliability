function plot_regime_correlations()
% PLOT_REGIME_CORRELATIONS
%
% Block C:
% Visualization of geometry-validity regimes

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

iterations = [geometryDB.iterations];

regime_id = [geometryDB.regime_id];

% =====================================
% REGIME COLORS
% =====================================

colors = lines(4);

% =====================================
% FIGURE 1
% GAMMA VS ERROR
% =====================================

figure;

hold on;

for r = 1:4

    idx = regime_id == r;

    scatter( ...
        gamma(idx), ...
        form_error(idx), ...
        60, ...
        colors(r,:), ...
        'filled');

end

xlabel('\gamma_{max}');

ylabel('FORM relative error');

title('Curvature vs FORM Error by Regime');

legend( ...
    'Asymptotic', ...
    'Curvature dominated', ...
    'Topology dominated', ...
    'Catastrophic', ...
    'Location', 'best');

grid on;

% =====================================
% FIGURE 2
% TOPOLOGY VS ERROR
% =====================================

figure;

hold on;

for r = 1:4

    idx = regime_id == r;

    scatter( ...
        topology(idx), ...
        form_error(idx), ...
        60, ...
        colors(r,:), ...
        'filled');

end

xlabel('Topology index');

ylabel('FORM relative error');

title('Topology vs FORM Error by Regime');

legend( ...
    'Asymptotic', ...
    'Curvature dominated', ...
    'Topology dominated', ...
    'Catastrophic', ...
    'Location', 'best');

grid on;

% =====================================
% FIGURE 3
% CONDITIONING VS ITERATIONS
% =====================================

condH = [geometryDB.cond_H];

figure;

hold on;

for r = 1:4

    idx = regime_id == r;

    scatter( ...
        condH(idx), ...
        iterations(idx), ...
        60, ...
        colors(r,:), ...
        'filled');

end

xlabel('cond(H)');

ylabel('FORM iterations');

title('Conditioning vs Iterations');

legend( ...
    'Asymptotic', ...
    'Curvature dominated', ...
    'Topology dominated', ...
    'Catastrophic', ...
    'Location', 'best');

grid on;

end