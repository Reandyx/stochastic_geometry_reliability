function plot_rare_geometry_coupling()
% PLOT_RARE_GEOMETRY_COUPLING
%
% BLOCK E — E5
% Rare-event geometry amplification
%
% Visualizes:
% - instability amplification
% - topology escalation
% - conditioning blow-up
% - catastrophic onset
% - rare-event geometry coupling
%
% Produces:
% 1. Coupled instability evolution
% 2. Rare-event amplification structure
% 3. Topology amplification
% 4. Conditioning collapse
% 5. Catastrophic onset evolution
% 6. Unified coupled instability field

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK E — RARE GEOMETRY COUPLING\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S = load( ...
    'results/blockE/rare_geometry_coupled.mat');

trajectory = S.trajectories;

states = trajectory.states;

N = length(states);

% =====================================
% EXTRACT ARRAYS
% =====================================

lambda = zeros(N,1);

gamma = zeros(N,1);

topology = zeros(N,1);

form_error = zeros(N,1);

condH = zeros(N,1);

beta = zeros(N,1);

capture = zeros(N,1);

for i = 1:N

    G = states(i).geometry;

    lambda(i) = states(i).lambda;

    gamma(i) = G.gamma_max;

    topology(i) = G.topology_index;

    form_error(i) = G.form_error;

    condH(i) = G.cond_H;

    beta(i) = G.beta;

    capture(i) = G.capture_ratio;

end

% =====================================
% CLEANUP
% =====================================

topology(isnan(topology)) = 0;

capture(isnan(capture)) = 1;

condH(isnan(condH)) = 0;

form_error(isnan(form_error)) = 0;

% =====================================
% COMPOSITE INSTABILITY
% =====================================

instability = ...
      gamma ...
    + topology ...
    + log10(1 + abs(condH));

% =====================================
% FIGURE 1
% COUPLED INSTABILITY EVOLUTION
% =====================================

figure;

plot( ...
    lambda, ...
    instability, ...
    '-o', ...
    'LineWidth', 2.5, ...
    'MarkerSize', 7);

hold on;

scatter( ...
    lambda(form_error > 1), ...
    instability(form_error > 1), ...
    180, ...
    'r', ...
    'filled');

xlabel('\lambda');

ylabel('Instability potential');

title('Rare-Geometry Coupled Instability Evolution');

legend( ...
    'Instability trajectory', ...
    'Catastrophic onset', ...
    'Location', 'best');

grid on;

% =====================================
% FIGURE 2
% RARE-EVENT AMPLIFICATION
% =====================================

figure;

scatter( ...
    beta, ...
    form_error, ...
    120, ...
    instability, ...
    'filled');

xlabel('\beta');

ylabel('FORM relative error');

title('Rare-Event Amplification of Geometry Instability');

cb = colorbar;

ylabel(cb, 'Instability potential');

grid on;

% =====================================
% FIGURE 3
% TOPOLOGY AMPLIFICATION
% =====================================

figure;

yyaxis left

plot( ...
    lambda, ...
    topology, ...
    '-o', ...
    'LineWidth', 2.5, ...
    'MarkerSize', 7);

ylabel('Topology index');

yyaxis right

plot( ...
    lambda, ...
    capture, ...
    '-s', ...
    'LineWidth', 2.5, ...
    'MarkerSize', 6);

ylabel('Capture ratio');

xlabel('\lambda');

title('Topology Fragmentation Amplification');

grid on;

% =====================================
% FIGURE 4
% CONDITIONING COLLAPSE
% =====================================

figure;

yyaxis left

plot( ...
    lambda, ...
    condH, ...
    '-o', ...
    'LineWidth', 2.5, ...
    'MarkerSize', 7);

ylabel('cond(H)');

yyaxis right

plot( ...
    lambda, ...
    form_error, ...
    '-s', ...
    'LineWidth', 2.5, ...
    'MarkerSize', 6);

ylabel('FORM relative error');

xlabel('\lambda');

title('Conditioning-Driven Instability Collapse');

grid on;

% =====================================
% FIGURE 5
% CATASTROPHIC APPROACH
% =====================================

figure;

plot( ...
    lambda, ...
    form_error, ...
    '-o', ...
    'LineWidth', 2.5, ...
    'MarkerSize', 7);

hold on;

idx_cat = form_error > 1;

scatter( ...
    lambda(idx_cat), ...
    form_error(idx_cat), ...
    180, ...
    'r', ...
    'filled');

xlabel('\lambda');

ylabel('FORM relative error');

title('Dynamic Catastrophic Transition Evolution');

legend( ...
    'Trajectory', ...
    'Catastrophic regime', ...
    'Location', 'best');

grid on;

% =====================================
% FIGURE 6
% UNIFIED COUPLED FIELD
% =====================================

figure;

scatter3( ...
    gamma, ...
    topology, ...
    form_error, ...
    140, ...
    beta, ...
    'filled');

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('FORM relative error');

title('Unified Rare-Geometry Instability Structure');

cb = colorbar;

ylabel(cb, '\beta');

grid on;

view(45,30);

% =====================================
% FIGURE 7
% TRANSITION COMPRESSION
% =====================================

figure;

transition_density = ...
    abs(diff(form_error));

lambda_mid = lambda(2:end);

plot( ...
    lambda_mid, ...
    transition_density, ...
    '-o', ...
    'LineWidth', 2.5, ...
    'MarkerSize', 7);

xlabel('\lambda');

ylabel('Transition compression');

title('Rare-Event Transition Compression');

grid on;

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('RARE-GEOMETRY COUPLING COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated figures:\n');

fprintf('  1 - Coupled instability evolution\n');

fprintf('  2 - Rare-event amplification\n');

fprintf('  3 - Topology amplification\n');

fprintf('  4 - Conditioning collapse\n');

fprintf('  5 - Catastrophic transition evolution\n');

fprintf('  6 - Unified coupled instability field\n');

fprintf('  7 - Transition compression\n');

end