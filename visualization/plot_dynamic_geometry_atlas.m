function plot_dynamic_geometry_atlas()
% PLOT_DYNAMIC_GEOMETRY_ATLAS
%
% BLOCK E — E8
% Unified Dynamic Geometry Atlas
%
% Final synthesis of:
% - geometry evolution
% - instability transitions
% - trajectory migration
% - catastrophic onset
% - dynamic validity organization
%
% Produces:
% 1. Dynamic geometry atlas
% 2. Trajectory flow organization
% 3. Instability basin structure
% 4. Dynamic transition corridors
% 5. Catastrophic attraction zones
% 6. Unified geometry evolution field

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK E — DYNAMIC GEOMETRY ATLAS\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S1 = load( ...
    'results/blockE/trajectory_descriptors.mat');

S2 = load( ...
    'results/final/geometry_occupancy.mat');

descriptors = S1.descriptors;

O = S2.occupancy;

GG = O.GG;
TT = O.TT;

transition_corridor = ...
    O.transition_corridor;

instability_field = ...
    O.instability_field;

density_map = ...
    O.density_map;

catastrophic_map = ...
    O.catastrophic_map;

traj_colors = lines(length(descriptors));

% =====================================
% BUILD DYNAMIC INSTABILITY FIELD
% =====================================

dynamic_field = zeros(size(GG));

for i = 1:length(descriptors)

    D = descriptors{i};

    for j = 1:length(D.gamma)

        gamma = D.gamma(j);

        topo = D.topology(j);

        err = D.form_error(j);

        if isnan(err)
            err = 0;
        end

        dist = ...
            (GG - gamma).^2 + ...
            (TT - topo).^2;

        local_field = ...
            err * exp(-8*dist);

        dynamic_field = ...
            dynamic_field + local_field;

    end

end

dynamic_field = ...
    dynamic_field ./ max(dynamic_field(:) + eps);

% =====================================
% FIGURE 1
% DYNAMIC GEOMETRY ATLAS
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    dynamic_field);

axis xy;

hold on;

contour( ...
    GG, TT, ...
    transition_corridor, ...
    8, ...
    'k', ...
    'LineWidth', 1.5);

for i = 1:length(descriptors)

    D = descriptors{i};

    plot( ...
        D.gamma, ...
        D.topology, ...
        '-o', ...
        'LineWidth', 2.5, ...
        'MarkerSize', 5, ...
        'Color', traj_colors(i,:));

end

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Unified Dynamic Geometry Atlas');

colorbar;

grid on;

% =====================================
% FIGURE 2
% TRAJECTORY FLOW STRUCTURE
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    density_map);

axis xy;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    dg = diff(D.gamma);

    dt = diff(D.topology);

    quiver( ...
        D.gamma(1:end-1), ...
        D.topology(1:end-1), ...
        dg, ...
        dt, ...
        0, ...
        'Color', traj_colors(i,:), ...
        'LineWidth', 1.5);

end

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Dynamic Geometry Flow Structure');

colorbar;

grid on;

% =====================================
% FIGURE 3
% INSTABILITY BASIN STRUCTURE
% =====================================

figure;

combined_instability = ...
    instability_field + dynamic_field;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    combined_instability);

axis xy;

hold on;

contour( ...
    GG, TT, ...
    catastrophic_map, ...
    10, ...
    'k', ...
    'LineWidth', 1.5);

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Dynamic Instability Basin Structure');

colorbar;

grid on;

% =====================================
% FIGURE 4
% DYNAMIC TRANSITION CORRIDORS
% =====================================

figure;

corridor_field = ...
    transition_corridor .* ...
    (1 + dynamic_field);

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    corridor_field);

axis xy;

hold on;

contour( ...
    GG, TT, ...
    corridor_field, ...
    12, ...
    'w', ...
    'LineWidth', 1.5);

for i = 1:length(descriptors)

    D = descriptors{i};

    scatter( ...
        D.gamma, ...
        D.topology, ...
        60, ...
        D.lambda, ...
        'filled');

end

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Dynamic Transition Corridor Evolution');

cb = colorbar;

ylabel(cb, '\lambda');

grid on;

% =====================================
% FIGURE 5
% CATASTROPHIC ATTRACTION ZONES
% =====================================

figure;

attraction_field = ...
    catastrophic_map .* dynamic_field;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    attraction_field);

axis xy;

hold on;

for i = 1:length(descriptors)

    D = descriptors{i};

    if D.catastrophic_onset

        idx = D.catastrophic_step;

        scatter( ...
            D.gamma(idx), ...
            D.topology(idx), ...
            250, ...
            'r', ...
            'filled');

    end

end

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Catastrophic Attraction Zones');

colorbar;

grid on;

% =====================================
% FIGURE 6
% UNIFIED EVOLUTION FIELD
% =====================================

figure;

unified_field = ...
      0.4 * dynamic_field ...
    + 0.3 * instability_field ...
    + 0.3 * transition_corridor;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    unified_field);

axis xy;

hold on;

contour( ...
    GG, TT, ...
    unified_field, ...
    12, ...
    'k', ...
    'LineWidth', 1.2);

for i = 1:length(descriptors)

    D = descriptors{i};

    plot( ...
        D.gamma, ...
        D.topology, ...
        '-', ...
        'LineWidth', 2.5, ...
        'Color', traj_colors(i,:));

end

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Unified Geometry Evolution Field');

colorbar;

grid on;

% =====================================
% FIGURE 7
% DYNAMIC OCCUPANCY EVOLUTION
% =====================================

figure;

occupancy_dynamic = ...
    density_map .* (1 + dynamic_field);

surf( ...
    GG, ...
    TT, ...
    occupancy_dynamic, ...
    'EdgeColor', 'none');

hold on;

mesh( ...
    GG, ...
    TT, ...
    unified_field, ...
    'EdgeColor', 'k', ...
    'FaceAlpha', 0);

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('Dynamic occupancy');

title('Dynamic Geometry Occupancy Evolution');

view(45,30);

colorbar;

grid on;

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('DYNAMIC GEOMETRY ATLAS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated figures:\n');

fprintf('  1 - Dynamic geometry atlas\n');

fprintf('  2 - Trajectory flow structure\n');

fprintf('  3 - Instability basin structure\n');

fprintf('  4 - Dynamic transition corridors\n');

fprintf('  5 - Catastrophic attraction zones\n');

fprintf('  6 - Unified evolution field\n');

fprintf('  7 - Dynamic occupancy evolution\n');

end