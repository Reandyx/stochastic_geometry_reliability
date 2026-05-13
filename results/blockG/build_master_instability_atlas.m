% =====================================================
% FILE:
% results/blockG/build_master_instability_atlas.m
%
% BLOCK G — MASTER INSTABILITY ATLAS
%
% PURPOSE:
% Final high-level synthesis visualization
% for the generalized geometry-instability
% framework.
%
% This script consolidates:
% - instability organization
% - collapse structure
% - transport migration
% - engineering amplification
% into a unified atlas representation.
%
% =====================================================

function master = build_master_instability_atlas()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK G — MASTER INSTABILITY ATLAS\n');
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
'results/blockG/dynamic_geometry_principles.mat');

S4 = load( ...
'results/blockG/engineering_interpretation_maps.mat');

instability = S1.instability;
collapse    = S2.collapse;
dynamic = S3.dynamics;
engineering = S4.engineering;

fprintf('Datasets loaded.\n');

% =====================================================
% EXTRACT VARIABLES
% =====================================================

Psi = normalize_field(instability.Psi);

D = normalize_field(instability.dim);

RHO = normalize_field(instability.rho);

T = normalize_field(instability.Tn);

S = normalize_field(instability.Sn);

K = normalize_field(instability.Kn);

M = normalize_field(instability.Mn);

collapse_index = ...
normalize_field( ...
collapse.collapse_index);

transition = ...
normalize_field( ...
collapse.transition_potential);

transport = ...
normalize_field( ...
dynamic.transport_mag);

collapse_drive = ...
normalize_field( ...
dynamic.collapse_drive);

engineering_field = normalize_field( ...
      engineering.vibration_instability ...
    + engineering.aeroelastic_coupling ...
    + engineering.fatigue_evolution ...
    + engineering.coupled_instability ...
    + engineering.rare_event_risk );

% =====================================================
% SYNTHESIS COORDINATES
% =====================================================

Xc = ...
0.30*D + ...
0.25*T + ...
0.20*S + ...
0.25*transition;

Yc = ...
0.35*Psi + ...
0.25*collapse_index + ...
0.20*transport + ...
0.20*engineering_field;

Intensity = ...
0.35*Psi + ...
0.25*collapse_index + ...
0.20*collapse_drive + ...
0.20*engineering_field;

% =====================================================
% GRID
% =====================================================

Nx = 220;
Ny = 220;

x = linspace(0,1,Nx);
y = linspace(0,1,Ny);

[X,Y] = meshgrid(x,y);

MASTER = zeros(size(X));

sigma = 0.08;

fprintf('\nConstructing master manifold...\n');

% =====================================================
% KERNEL RECONSTRUCTION
% =====================================================

for i = 1:length(Xc)

    dx = X - Xc(i);
    dy = Y - Yc(i);

    r2 = dx.^2 + dy.^2;

    kernel = exp(-r2/(2*sigma^2));

    MASTER = ...
        MASTER + ...
        Intensity(i)*kernel;

end

MASTER = MASTER ./ max(MASTER(:));

% =====================================================
% REGIME EXTRACTION
% =====================================================

stable_level     = 0.25;
compressed_level = 0.50;
precursor_level  = 0.75;

% =====================================================
% FIGURE 1
% MASTER INSTABILITY LANDSCAPE
% =====================================================

figure('Color','w');

surf( ...
    X, ...
    Y, ...
    MASTER, ...
    'EdgeColor','none');

hold on;

contour3( ...
    X, ...
    Y, ...
    MASTER, ...
    [stable_level ...
     compressed_level ...
     precursor_level], ...
    'k', ...
    'LineWidth',2);

xlabel('Generalized geometry organization');

ylabel('Instability amplification');

zlabel('Unified instability intensity');

title('Master Geometry-Instability Atlas');

view(45,35);

camlight headlight;
lighting gouraud;

material dull;

grid on;
box on;

colorbar;

saveas(gcf, ...
'results/blockG/figures/master_instability_atlas.png');

% =====================================================
% FIGURE 2
% COLLAPSE CORRIDOR STRUCTURE
% =====================================================

figure('Color','w');

imagesc(MASTER);

axis equal tight;

hold on;

contour( ...
    MASTER, ...
    [stable_level stable_level], ...
    'LineWidth',2);

contour( ...
    MASTER, ...
    [compressed_level compressed_level], ...
    'LineWidth',2);

contour( ...
    MASTER, ...
    [precursor_level precursor_level], ...
    'LineWidth',3);

title('Collapse Corridor Organization');

xlabel('Geometry manifold coordinate');

ylabel('Instability manifold coordinate');

colorbar;

saveas(gcf, ...
'results/blockG/figures/collapse_corridor_organization.png');

% =====================================================
% FIGURE 3
% TRANSPORT-COLLAPSE OVERLAY
% =====================================================

figure('Color','w');

surf( ...
    X, ...
    Y, ...
    MASTER, ...
    'EdgeColor','none');

hold on;

quiver3( ...
    Xc, ...
    Yc, ...
    Intensity, ...
    0.15*(transport - 0.5), ...
    0.15*(collapse_drive - 0.5), ...
    zeros(size(transport)), ...
    0.8, ...
    'k', ...
    'LineWidth',1.5);

xlabel('Geometry organization');

ylabel('Transport escalation');

zlabel('Instability intensity');

title('Transport-Collapse Migration Structure');

view(50,30);

camlight;
lighting phong;

grid on;
box on;

colorbar;

saveas(gcf, ...
'results/blockG/figures/transport_collapse_overlay.png');

% =====================================================
% STORE
% =====================================================

master = struct();

master.X = X;
master.Y = Y;

master.MASTER = MASTER;

master.Xc = Xc;
master.Yc = Yc;

master.Intensity = Intensity;

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockG/master_instability_atlas.mat', ...
'master');

fprintf('\n');
fprintf('=====================================\n');
fprintf('MASTER INSTABILITY ATLAS COMPLETE\n');
fprintf('=====================================\n');

fprintf('\nSaved:\n');

fprintf('results/blockG/master_instability_atlas.mat\n');

fprintf('\nFigures saved to:\n');

fprintf('results/blockG/figures/\n');

end

% =====================================================
% NORMALIZATION
% =====================================================

function y = normalize_field(x)

x = x(:);

xmin = min(x);
xmax = max(x);

y = (x - xmin) ./ (xmax - xmin + eps);

end