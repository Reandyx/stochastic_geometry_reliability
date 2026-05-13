% =====================================================
% FILE:
% results/blockG/build_collapse_manifold_atlas.m
%
% BLOCK G — G4/G8
% Collapse Manifold Atlas
%
% PURPOSE:
% Builds smooth geometric instability
% manifolds from G3/G4 instability fields.
%
% Replaces discrete scatter visualization
% with interpolated collapse landscapes.
%
% =====================================================
function atlas = build_collapse_manifold_atlas()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK G — COLLAPSE MANIFOLD ATLAS\n');
fprintf('=====================================\n');

% =====================================
% OUTPUT DIRECTORIES
% =====================================

if ~exist('results/blockG','dir')
    mkdir('results/blockG');
end

if ~exist('results/blockG/figures','dir')
    mkdir('results/blockG/figures');
end

% =====================================
% LOAD DATA
% =====================================

fprintf('\nLoading datasets...\n');

S1 = load( ...
'results/blockG/instability_functional.mat');

S2 = load( ...
'results/blockG/collapse_boundary_analysis.mat');

instability = S1.instability;
collapse = S2.collapse;

fprintf('Datasets loaded.\n');

% =====================================
% EXTRACT VARIABLES
% =====================================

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

dc = collapse.dc_signed(:);

% =====================================
% NORMALIZATION
% =====================================

Dn = normalize_field(D);

RHOn = normalize_field(RHO);

X1 = normalize_field(T + S);

X2 = normalize_field(K + M);

Psi_n = normalize_field(Psi);

collapse_n = normalize_field(collapse_index);

transition_n = normalize_field(transition);

% =====================================
% GRID
% =====================================

Nx = 120;
Ny = 120;

x = linspace(0,1,Nx);
y = linspace(0,1,Ny);

[X,Y] = meshgrid(x,y);

sigma = 0.10;

% =====================================
% FIELD 1
% GENERALIZED INSTABILITY FIELD
% =====================================

fprintf('\nConstructing smooth fields...\n');

Psi_field = zeros(size(X));

for i = 1:length(Psi)

    dx = X - Dn(i);
    dy = Y - RHOn(i);

    r2 = dx.^2 + dy.^2;

    kernel = exp(-r2/(2*sigma^2));

    Psi_field = ...
        Psi_field + Psi_n(i)*kernel;

end

Psi_field = ...
Psi_field ./ max(Psi_field(:));

% =====================================
% FIELD 2
% COLLAPSE MANIFOLD
% =====================================

Collapse_field = zeros(size(X));

for i = 1:length(Psi)

    dx = X - X1(i);
    dy = Y - X2(i);

    r2 = dx.^2 + dy.^2;

    kernel = exp(-r2/(2*sigma^2));

    Collapse_field = ...
        Collapse_field + ...
        collapse_n(i)*kernel;

end

Collapse_field = ...
Collapse_field ./ max(Collapse_field(:));

% =====================================
% FIELD 3
% PRECURSOR RIDGE
% =====================================

Corridor_field = zeros(size(X));

for i = 1:length(Psi)

    dx = X - transition_n(i);
    dy = Y - collapse_n(i);

    r2 = dx.^2 + dy.^2;

    kernel = exp(-r2/(2*sigma^2));

    Corridor_field = ...
        Corridor_field + ...
        corridor(i)*kernel;

end

Corridor_field = ...
Corridor_field ./ max(Corridor_field(:));

% =====================================
% FIELD 4
% CATASTROPHIC DISTANCE
% =====================================

Tn2 = normalize_field(T);
Sn2 = normalize_field(S);

Distance_field = zeros(size(X));

for i = 1:length(Psi)

    dx = X - Tn2(i);
    dy = Y - Sn2(i);

    r2 = dx.^2 + dy.^2;

    kernel = exp(-r2/(2*sigma^2));

    Distance_field = ...
        Distance_field + ...
        dc(i)*kernel;

end

Distance_field = tanh(3*Distance_field);

% =====================================
% FIELD 5
% TRANSITION SURFACE
% =====================================

Transition_field = zeros(size(X));

for i = 1:length(Psi)

    dx = X - Dn(i);
    dy = Y - transition_n(i);

    r2 = dx.^2 + dy.^2;

    kernel = exp(-r2/(2*sigma^2));

    Transition_field = ...
        Transition_field + ...
        collapse_n(i)*kernel;

end

Transition_field = ...
Transition_field ./ max(Transition_field(:));

% =====================================
% FIELD 6
% UNIFIED ATLAS
% =====================================

Unified_field = ...
      0.35*Psi_field ...
    + 0.30*Collapse_field ...
    + 0.20*Corridor_field ...
    + 0.15*Transition_field;

Unified_field = ...
Unified_field ./ max(Unified_field(:));

% =====================================
% FIGURE 1
% =====================================

figure;

surf(X,Y,Psi_field, ...
'EdgeColor','none');

hold on;

contour3(X,Y,Psi_field,12,'k');

title('Generalized Instability Landscape');

xlabel('Normalized dimension');

ylabel('Normalized dependence');

zlabel('\Psi field');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

% =====================================
% FIGURE 2
% =====================================

figure;

surf(X,Y,Collapse_field, ...
'EdgeColor','none');

hold on;

contour3(X,Y,Collapse_field,14,'k');

title('Collapse Manifold');

xlabel('Fragmentation-compression');

ylabel('Conditioning-multiplicity');

zlabel('Collapse intensity');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

% =====================================
% FIGURE 3
% =====================================

figure;

surf(X,Y,Corridor_field, ...
'EdgeColor','none');

hold on;

contour3(X,Y,Corridor_field,14,'k');

title('Precursor Ridge Structure');

xlabel('Transition potential');

ylabel('Collapse index');

zlabel('Corridor intensity');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

% =====================================
% FIGURE 4
% =====================================

figure;

surf(X,Y,Distance_field, ...
'EdgeColor','none');

hold on;

contour3(X,Y,Distance_field, ...
[-0.6 -0.3 0], ...
'k','LineWidth',2);

title('Catastrophic Distance Landscape');

xlabel('Topology');

ylabel('Spectral collapse');

zlabel('Signed collapse distance');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

% =====================================
% FIGURE 5
% =====================================

figure;

surf(X,Y,Transition_field, ...
'EdgeColor','none');

hold on;

contour3(X,Y,Transition_field,15,'k');

title('Collapse Transition Surface');

xlabel('Dimension');

ylabel('Transition potential');

zlabel('Collapse intensity');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

% =====================================
% FIGURE 6
% =====================================

figure;

surf(X,Y,Unified_field, ...
'EdgeColor','none');

hold on;

contour3(X,Y,Unified_field, ...
[0.25 0.50 0.75], ...
'k','LineWidth',2);

title('Unified Collapse Atlas');

xlabel('Transition potential');

ylabel('Collapse index');

zlabel('\Psi');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

% =====================================
% STORE
% =====================================

atlas = struct();

atlas.Psi_field = Psi_field;

atlas.Collapse_field = Collapse_field;

atlas.Corridor_field = Corridor_field;

atlas.Distance_field = Distance_field;

atlas.Transition_field = Transition_field;

atlas.Unified_field = Unified_field;

% =====================================
% SAVE
% =====================================

save( ...
'results/blockG/collapse_manifold_atlas.mat', ...
'atlas');

fprintf('\n');
fprintf('=====================================\n');
fprintf('COLLAPSE MANIFOLD ATLAS COMPLETE\n');
fprintf('=====================================\n');

end

% =====================================
% NORMALIZATION
% =====================================

function y = normalize_field(x)

xmin = min(x);
xmax = max(x);

y = (x - xmin) ./ (xmax - xmin + eps);

end