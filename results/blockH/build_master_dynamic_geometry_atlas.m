function atlas = build_master_dynamic_geometry_atlas()
% BUILD_MASTER_DYNAMIC_GEOMETRY_ATLAS
%
% BLOCK H — H8.1
%
% Unified stochastic dynamic
% geometry atlas synthesis.

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK H — MASTER DYNAMIC ATLAS\n');
fprintf('=====================================\n');

% =====================================
% OUTPUT DIRECTORIES
% =====================================

if ~exist('results/blockH','dir')
    mkdir('results/blockH');
end

if ~exist('results/blockH/figures','dir')
    mkdir('results/blockH/figures');
end

% =====================================
% LOAD DATASETS
% =====================================

fprintf('\nLoading dynamic datasets...\n');

% =====================================
% STOCHASTIC DYNAMICS
% =====================================

S1 = load( ...
'results/blockH/stochastic_descriptor_dynamics.mat');

% =====================================
% BASINS
% =====================================

S2 = load( ...
'results/blockH/instability_basins.mat');

% =====================================
% CORRIDORS
% =====================================

S3 = load( ...
'results/blockH/transport_corridors.mat');

% =====================================
% RARE-EVENT TRANSPORT
% =====================================

S4 = load( ...
'results/blockH/rare_event_transport.mat');

% =====================================
% STABILIZED TRANSPORT
% =====================================

S5 = load( ...
'results/blockH/stabilized_transport.mat');

% =====================================
% COMPETING ATTRACTORS
% =====================================

S6 = load( ...
'results/blockH/competing_attractors.mat');

fprintf('Datasets loaded.\n');

% =====================================
% EXTRACT
% =====================================

Xs = S1.result.X;

Xr = S4.result.X;

Xstab = S5.result.X;

Xcomp = S6.result.X;

corridor = S3.corridors;

basins = S2.basins;

% =====================================
% COMBINE STATES
% =====================================

Xall = [ ...
Xs
Xr
Xstab
Xcomp ];

gamma = Xall(:,1);

T = Xall(:,2);

S = Xall(:,3);

Psi = Xall(:,4);

PiC = Xall(:,5);

% =====================================
% NORMALIZATION
% =====================================

gamma_n = normalize_field(gamma);

T_n = normalize_field(T);

Psi_n = normalize_field(Psi);

PiC_n = normalize_field(PiC);

% =====================================
% DYNAMIC ORGANIZATION FIELD
% =====================================

Omega = ...
      0.30*gamma_n ...
    + 0.25*T_n ...
    + 0.25*Psi_n ...
    + 0.20*PiC_n;

Omega = normalize_field(Omega);

% =====================================
% TRANSPORT INTENSITY
% =====================================

transport_intensity = ...
sqrt( ...
      gamma_n.^2 ...
    + T_n.^2 ...
    + Psi_n.^2);

transport_intensity = ...
normalize_field(transport_intensity);

% =====================================
% COLLAPSE ORGANIZATION
% =====================================

collapse_field = ...
0.6*Psi_n + 0.4*PiC_n;

collapse_field = ...
normalize_field(collapse_field);

% =====================================
% FIGURE 1
% MASTER DYNAMIC ATLAS
% =====================================

figure;

scatter3( ...
gamma_n, ...
T_n, ...
Psi_n, ...
25, ...
Omega, ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Master Dynamic Geometry Atlas');

view(45,30);

grid on;

colorbar;

saveas(gcf, ...
'results/blockH/figures/master_dynamic_atlas.png');

% =====================================
% FIGURE 2
% COLLAPSE ORGANIZATION ATLAS
% =====================================

figure;

scatter3( ...
Psi_n, ...
PiC_n, ...
collapse_field, ...
25, ...
collapse_field, ...
'filled');

xlabel('\Psi');

ylabel('\Pi_C');

zlabel('Collapse organization');

title('Collapse Migration Atlas');

view(45,30);

grid on;

colorbar;

saveas(gcf, ...
'results/blockH/figures/collapse_migration_atlas.png');

% =====================================
% FIGURE 3
% TRANSPORT CORRIDOR ATLAS
% =====================================

figure;

imagesc(corridor.density);

axis image;

title('Transport Corridor Density');

colorbar;

saveas(gcf, ...
'results/blockH/figures/corridor_density_atlas.png');

% =====================================
% FIGURE 4
% BASIN ORGANIZATION
% =====================================

figure;

scatter3( ...
gamma_n, ...
T_n, ...
Psi_n, ...
25, ...
collapse_field, ...
'filled');

hold on;

C = basins.centers;

scatter3( ...
normalize_field(C(:,1)), ...
normalize_field(C(:,2)), ...
normalize_field(C(:,4)), ...
500, ...
'r', ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Metastable Basin Organization');

view(45,30);

grid on;

colorbar;

saveas(gcf, ...
'results/blockH/figures/basin_organization_atlas.png');

% =====================================
% FIGURE 5
% TRANSPORT-COLLAPSE ORGANIZATION
% =====================================

figure;

scatter3( ...
transport_intensity, ...
collapse_field, ...
Omega, ...
30, ...
Omega, ...
'filled');

xlabel('Transport intensity');

ylabel('Collapse organization');

zlabel('\Omega');

title('Transport-Collapse Organization');

view(45,30);

grid on;

colorbar;

saveas(gcf, ...
'results/blockH/figures/transport_collapse_atlas.png');

% =====================================
% FIGURE 6
% ATTRACTOR CAPTURE ORGANIZATION
% =====================================

figure;

plot3( ...
Xcomp(:,1), ...
Xcomp(:,2), ...
Xcomp(:,4), ...
'LineWidth',2);

hold on;

scatter3( ...
S6.result.A_stable(1), ...
S6.result.A_stable(2), ...
S6.result.A_stable(4), ...
500, ...
'g', ...
'filled');

scatter3( ...
S6.result.A_collapse(1), ...
S6.result.A_collapse(2), ...
S6.result.A_collapse(4), ...
500, ...
'r', ...
'filled');

xlabel('\gamma');

ylabel('T');

zlabel('\Psi');

title('Attractor Capture Dynamics');

view(45,30);

grid on;

saveas(gcf, ...
'results/blockH/figures/attractor_capture_atlas.png');

% =====================================
% STORE
% =====================================

atlas = struct();

atlas.Xall = Xall;

atlas.Omega = Omega;

atlas.transport_intensity = ...
transport_intensity;

atlas.collapse_field = ...
collapse_field;

atlas.basins = basins;

atlas.corridor = corridor;

% =====================================
% SAVE
% =====================================

save( ...
'results/blockH/master_dynamic_atlas.mat', ...
'atlas');

fprintf('\n');
fprintf('=====================================\n');
fprintf('MASTER DYNAMIC ATLAS COMPLETE\n');
fprintf('=====================================\n');

fprintf('\nTotal dynamic states: %d\n', ...
size(Xall,1));

fprintf('\nSaved:\n');

fprintf( ...
'results/blockH/master_dynamic_atlas.mat\n');

fprintf('\nFigures saved to:\n');

fprintf( ...
'results/blockH/figures/\n');

end

% =====================================
% NORMALIZATION
% =====================================

function y = normalize_field(x)

xmin = min(x(:));

xmax = max(x(:));

y = (x - xmin) ./ ...
    (xmax - xmin + eps);

end