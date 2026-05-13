function dynamics = dynamic_geometry_principles()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK G — DYNAMIC GEOMETRY PRINCIPLES\n');
fprintf('=====================================\n');

% =====================================================
% OUTPUT DIRECTORIES
% =====================================================

if ~exist('results/blockG','dir')
    mkdir('results/blockG');
end

if ~exist('results/blockG/figures','dir')
    mkdir('results/blockG/figures');
end

% =====================================================
% LOAD DATA
% =====================================================

fprintf('\nLoading datasets...\n');

S1 = load( ...
'results/blockG/instability_functional.mat');

S2 = load( ...
'results/blockG/collapse_boundary_analysis.mat');

S3 = load( ...
'results/blockG/collapse_manifold_atlas.mat');

instability = S1.instability;
collapse = S2.collapse;
atlas = S3.atlas;

fprintf('Datasets loaded.\n');

% =====================================================
% EXTRACT VARIABLES
% =====================================================

Psi = instability.Psi(:);

D = instability.dim(:);

RHO = instability.rho(:);

T = instability.Tn(:);

S = instability.Sn(:);

K = instability.Kn(:);

M = instability.Mn(:);

transition = ...
collapse.transition_potential(:);

collapse_index = ...
collapse.collapse_index(:);

corridor = ...
collapse.corridor_intensity(:);

% =====================================================
% NORMALIZATION
% =====================================================

Dn = normalize_field(D);

RHOn = normalize_field(RHO);

Psi_n = normalize_field(Psi);

collapse_n = normalize_field(collapse_index);

transition_n = normalize_field(transition);

frag = normalize_field(T + S);

cond = normalize_field(K + M);

% =====================================================
% GEOMETRIC TRANSPORT FIELD
% =====================================================

fprintf('\nConstructing geometric transport fields...\n');

transport_x = ...
      0.6*gradient_vector(frag)
    + 0.4*gradient_vector(transition_n);

transport_y = ...
      0.6*gradient_vector(cond)
    + 0.4*gradient_vector(Psi_n);

transport_mag = ...
sqrt(transport_x.^2 + transport_y.^2);

% =====================================================
% MIGRATION TRAJECTORIES
% =====================================================

fprintf('Generating migration pathways...\n');

n_paths = 12;

paths = cell(n_paths,1);

for p = 1:n_paths

    x = rand()*0.3;
    y = rand()*0.3;

    traj = zeros(60,2);

    for k = 1:60

        idx = randi(length(transport_x));

        vx = transport_x(idx);
        vy = transport_y(idx);

        x = x + 0.02*vx;
        y = y + 0.02*vy;

        x = min(max(x,0),1);
        y = min(max(y,0),1);

        traj(k,:) = [x y];

    end

    paths{p} = traj;

end

% =====================================================
% COLLAPSE MIGRATION FIELD
% =====================================================

collapse_drive = ...
      0.5*collapse_n ...
    + 0.3*Psi_n ...
    + 0.2*corridor;

collapse_drive = ...
normalize_field(collapse_drive);

% =====================================================
% GEOMETRY EVOLUTION FIELD
% =====================================================

evolution_field = ...
      0.35*frag ...
    + 0.35*cond ...
    + 0.30*Psi_n;

evolution_field = ...
normalize_field(evolution_field);

% =====================================================
% FIGURE 1
% GEOMETRIC TRANSPORT FIELD
% =====================================================

figure;

scatter( ...
    frag, ...
    cond, ...
    180, ...
    transport_mag, ...
    'filled');

hold on;

quiver( ...
    frag, ...
    cond, ...
    transport_x, ...
    transport_y, ...
    0.6, ...
    'k');

xlabel('Fragmentation-compression');

ylabel('Conditioning-multiplicity');

title('Geometric Transport Field');

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/geometric_transport_field.png');

% =====================================================
% FIGURE 2
% COLLAPSE MIGRATION PATHWAYS
% =====================================================

figure;

hold on;

for p = 1:n_paths

    traj = paths{p};

    plot( ...
        traj(:,1), ...
        traj(:,2), ...
        'LineWidth',2);

    scatter( ...
        traj(end,1), ...
        traj(end,2), ...
        120, ...
        'filled');

end

xlabel('Geometric coordinate x');

ylabel('Geometric coordinate y');

title('Collapse Migration Pathways');

grid on;

saveas(gcf, ...
'results/blockG/figures/collapse_migration_pathways.png');

% =====================================================
% FIGURE 3
% EVOLUTION ORGANIZATION
% =====================================================

figure;

scatter3( ...
    Dn, ...
    RHOn, ...
    evolution_field, ...
    220, ...
    evolution_field, ...
    'filled');

xlabel('Normalized dimension');

ylabel('Normalized dependence');

zlabel('Evolution intensity');

title('Geometry Evolution Organization');

view(45,30);

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/evolution_organization.png');

% =====================================================
% FIGURE 4
% COLLAPSE TRANSPORT ORGANIZATION
% =====================================================

figure;

scatter3( ...
    transition_n, ...
    collapse_n, ...
    collapse_drive, ...
    220, ...
    collapse_drive, ...
    'filled');

xlabel('Transition potential');

ylabel('Collapse index');

zlabel('Collapse drive');

title('Collapse Transport Organization');

view(45,30);

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/collapse_transport_organization.png');

% =====================================================
% FIGURE 5
% INSTABILITY TRANSPORT CORRIDORS
% =====================================================

figure;

scatter3( ...
    frag, ...
    cond, ...
    corridor, ...
    220, ...
    corridor, ...
    'filled');

xlabel('Fragmentation-compression');

ylabel('Conditioning-multiplicity');

zlabel('Corridor intensity');

title('Instability Transport Corridors');

view(45,30);

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/instability_transport_corridors.png');

% =====================================================
% FIGURE 6
% UNIFIED DYNAMIC GEOMETRY MAP
% =====================================================

figure;

scatter3( ...
    evolution_field, ...
    collapse_drive, ...
    Psi_n, ...
    260, ...
    transition_n, ...
    'filled');

xlabel('Evolution field');

ylabel('Collapse drive');

zlabel('\Psi');

title('Unified Dynamic Geometry Map');

view(45,30);

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/unified_dynamic_geometry_map.png');

% =====================================================
% STORE
% =====================================================

dynamics = struct();

dynamics.transport_x = transport_x;
dynamics.transport_y = transport_y;
dynamics.transport_mag = transport_mag;

dynamics.collapse_drive = collapse_drive;
dynamics.evolution_field = evolution_field;

dynamics.paths = paths;

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockG/dynamic_geometry_principles.mat', ...
'dynamics');

fprintf('\n');
fprintf('=====================================\n');
fprintf('DYNAMIC GEOMETRY PRINCIPLES COMPLETE\n');
fprintf('=====================================\n');

fprintf('\nSaved:\n');

fprintf('results/blockG/dynamic_geometry_principles.mat\n');

fprintf('\nFigures saved to:\n');

fprintf('results/blockG/figures/\n');

end

% =====================================================
% HELPER
% =====================================================

function y = normalize_field(x)

xmin = min(x);
xmax = max(x);

y = (x - xmin) ./ (xmax - xmin + eps);

end

% =====================================================
% SIMPLE GRADIENT ESTIMATOR
% =====================================================

function g = gradient_vector(x)

g = zeros(size(x));

g(2:end-1) = ...
0.5*(x(3:end)-x(1:end-2));

g(1) = g(2);
g(end) = g(end-1);

end