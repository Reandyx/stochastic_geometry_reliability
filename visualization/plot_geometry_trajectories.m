function plot_geometry_trajectories()
% PLOT_GEOMETRY_TRAJECTORIES
%
% BLOCK E:
% Dynamic geometry evolution visualization
%
% Produces:
% 1. Geometry phase-space trajectories
% 2. Regime migration evolution
% 3. Instability escalation
% 4. Topology fragmentation evolution
% 5. Dynamic geometry atlas overlay

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK E — GEOMETRY TRAJECTORIES\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S1 = load( ...
    'results/blockE/trajectory_descriptors.mat');

descriptors = S1.descriptors;

% -------------------------------------
% Optional Block D atlas
% -------------------------------------

atlas_exists = exist( ...
    'results/final/geometry_occupancy.mat', ...
    'file');

if atlas_exists

    S2 = load( ...
        'results/final/geometry_occupancy.mat');

    O = S2.occupancy;

end

% =====================================
% COLORS
% =====================================

traj_colors = lines(length(descriptors));

% =====================================
% FIGURE 1
% PHASE-SPACE TRAJECTORIES
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    gamma = D.gamma;

    topology = D.topology;

    plot( ...
        gamma, ...
        topology, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

    % ---------------------------------
    % Direction arrows
    % ---------------------------------

    for k = 1:length(gamma)-1

        quiver( ...
            gamma(k), ...
            topology(k), ...
            gamma(k+1)-gamma(k), ...
            topology(k+1)-topology(k), ...
            0, ...
            'Color', traj_colors(i,:), ...
            'MaxHeadSize', 0.5);

    end

end

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Dynamic Geometry Phase-Space Trajectories');

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Location', 'best');

grid on;

% =====================================
% FIGURE 2
% REGIME MIGRATION
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    plot( ...
        D.lambda, ...
        D.regime_id, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

end

xlabel('\lambda');

ylabel('Regime ID');

title('Dynamic Regime Migration');

yticks([1 2 3 4]);

yticklabels({ ...
    'Asymptotic', ...
    'Curvature', ...
    'Topology', ...
    'Catastrophic'});

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Location', 'best');

% =====================================
% FIGURE 3
% INSTABILITY ESCALATION
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    instability = ...
        D.gamma + ...
        D.topology + ...
        log10(1 + abs(D.condH));

    plot( ...
        D.lambda, ...
        instability, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

end

xlabel('\lambda');

ylabel('Instability potential');

title('Dynamic Instability Escalation');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Location', 'best');

% =====================================
% FIGURE 4
% TOPOLOGY EVOLUTION
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    plot( ...
        D.lambda, ...
        D.topology, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

end

xlabel('\lambda');

ylabel('Topology index');

title('Dynamic Topology Fragmentation Evolution');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Location', 'best');

% =====================================
% FIGURE 5
% FORM ERROR EVOLUTION
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    plot( ...
        D.lambda, ...
        D.form_error, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

end

xlabel('\lambda');

ylabel('FORM relative error');

title('Dynamic Validity Evolution');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Location', 'best');

% =====================================
% FIGURE 6
% DYNAMIC ATLAS OVERLAY
% =====================================

if atlas_exists

    figure;

    hold on;

    % ---------------------------------
    % Atlas background
    % ---------------------------------

    imagesc( ...
        O.gamma_grid, ...
        O.topology_grid, ...
        O.transition_corridor);

    axis xy;

    colormap(parula);

    colorbar;

    % ---------------------------------
    % Overlay trajectories
    % ---------------------------------

    for i = 1:length(descriptors)

        D = descriptors{i};

        plot( ...
            D.gamma, ...
            D.topology, ...
            '-o', ...
            'LineWidth', 3, ...
            'MarkerSize', 6, ...
            'Color', traj_colors(i,:));

    end

    xlabel('\gamma_{max}');

    ylabel('Topology index');

    title('Dynamic Geometry Flow Over Transition Atlas');

    grid on;

    legend( ...
        'Curvature evolution', ...
        'Topology evolution', ...
        'Rare-event evolution', ...
        'Coupled evolution', ...
        'Location', 'best');

end

% =====================================
% FIGURE 7
% CATASTROPHIC ONSET MARKERS
% =====================================

figure;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    plot( ...
        D.lambda, ...
        D.form_error, ...
        '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 6, ...
        'Color', traj_colors(i,:));

    % ---------------------------------
    % Catastrophic onset marker
    % ---------------------------------

    if D.catastrophic_onset

        idx = D.catastrophic_step;

        scatter( ...
            D.lambda(idx), ...
            D.form_error(idx), ...
            150, ...
            'r', ...
            'filled');

    end

end

xlabel('\lambda');

ylabel('FORM relative error');

title('Dynamic Catastrophic Onset Detection');

grid on;

legend( ...
    'Curvature evolution', ...
    'Topology evolution', ...
    'Rare-event evolution', ...
    'Coupled evolution', ...
    'Catastrophic onset', ...
    'Location', 'best');

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('TRAJECTORY VISUALIZATION COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated figures:\n');

fprintf('  1 - Phase-space trajectories\n');

fprintf('  2 - Regime migration\n');

fprintf('  3 - Instability escalation\n');

fprintf('  4 - Topology evolution\n');

fprintf('  5 - Validity evolution\n');

fprintf('  6 - Dynamic atlas overlay\n');

fprintf('  7 - Catastrophic onset\n');

end