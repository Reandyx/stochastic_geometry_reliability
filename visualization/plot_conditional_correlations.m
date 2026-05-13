function plot_conditional_correlations()
% PLOT_CONDITIONAL_CORRELATIONS
%
% Block C:
% Conditional geometry-validity plots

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

regime_id = [geometryDB.regime_id];

condH = [geometryDB.cond_H];

iterations = [geometryDB.iterations];

% =====================================
% COLORS
% =====================================

colors = lines(4);

% =====================================
% CONNECTED VS FRAGMENTED
% =====================================

idx_connected = topology < 0.10;

idx_fragmented = topology >= 0.10;

% =====================================
% FIGURE 1
% CONNECTED ONLY
% =====================================

figure;

scatter( ...
    gamma(idx_connected), ...
    form_error(idx_connected), ...
    70, ...
    'filled');

xlabel('\gamma_{max}');

ylabel('FORM relative error');

title('Connected Topology: Curvature vs Error');

grid on;

% =====================================
% FIGURE 2
% FRAGMENTED ONLY
% =====================================

figure;

scatter( ...
    gamma(idx_fragmented), ...
    form_error(idx_fragmented), ...
    70, ...
    'filled');

xlabel('\gamma_{max}');

ylabel('FORM relative error');

title('Fragmented Topology: Curvature vs Error');

grid on;

% =====================================
% FIGURE 3
% REGIME MAP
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

title('Geometry-Validity Regime Map');

legend( ...
    'Asymptotic', ...
    'Curvature dominated', ...
    'Topology dominated', ...
    'Catastrophic', ...
    'Location', 'best');

grid on;

% =====================================
% FIGURE 4
% CONDITIONING
% =====================================

figure;

scatter( ...
    condH, ...
    iterations, ...
    70, ...
    regime_id, ...
    'filled');

xlabel('cond(H)');

ylabel('FORM iterations');

title('Conditioning vs Iterations');

colorbar;

grid on;

end