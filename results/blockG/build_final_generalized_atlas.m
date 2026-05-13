function atlas = build_final_generalized_atlas()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK G — FINAL GENERALIZED ATLAS\n');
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
% LOAD DATASETS
% =====================================================

fprintf('\nLoading atlas datasets...\n');

S1 = load( ...
'results/blockG/instability_functional.mat');

S2 = load( ...
'results/blockG/collapse_boundary_analysis.mat');

S3 = load( ...
'results/blockG/dynamic_geometry_principles.mat');

S4 = load( ...
'results/blockG/engineering_interpretation_manifolds.mat');

% robust loading

fn1 = fieldnames(S1);
fn2 = fieldnames(S2);
fn3 = fieldnames(S3);
fn4 = fieldnames(S4);

instability = S1.(fn1{1});
collapse    = S2.(fn2{1});
dynamic     = S3.(fn3{1});
eng         = S4.(fn4{1});

fprintf('Datasets loaded.\n');

% =====================================================
% PRIMARY VARIABLES
% =====================================================

Psi = normalize_field( ...
instability.Psi(:));

T = normalize_field( ...
instability.Tn(:));

S = normalize_field( ...
instability.Sn(:));

K = normalize_field( ...
instability.Kn(:));

M = normalize_field( ...
instability.Mn(:));

D = normalize_field( ...
instability.dim(:));

RHO = normalize_field( ...
instability.rho(:));

transition = normalize_field( ...
collapse.transition_potential(:));

collapse_index = normalize_field( ...
collapse.collapse_index(:));

transport = normalize_field( ...
dynamic.transport_mag(:));

evolution = normalize_field( ...
dynamic.evolution_field(:));

% =====================================================
% GLOBAL GRID
% =====================================================

fprintf('\nConstructing generalized atlas...\n');

N = 180;

x = linspace(0,1,N);
y = linspace(0,1,N);

[X,Y] = meshgrid(x,y);

sigma = 0.08;

% =====================================================
% MASTER FIELDS
% =====================================================

F_instability = zeros(size(X));

F_scaling = zeros(size(X));

F_collapse = zeros(size(X));

F_transport = zeros(size(X));

F_engineering = zeros(size(X));

% =====================================================
% BUILD ORGANIZATION FIELDS
% =====================================================

for i = 1:length(Psi)

    % ---------------------------------
    % instability coordinates
    % ---------------------------------

    xi = T(i) + 0.30*S(i);

    yi = K(i) + 0.25*M(i);

    % ---------------------------------
    % scaling coordinates
    % ---------------------------------

    xs = D(i);

    ys = Psi(i);

    % ---------------------------------
    % collapse coordinates
    % ---------------------------------

    xc = transition(i);

    yc = collapse_index(i);

    % ---------------------------------
    % transport coordinates
    % ---------------------------------

    xt = transport(i);

    yt = evolution(i);

    % ---------------------------------
    % kernels
    % ---------------------------------

    KI = gaussian_kernel(X,Y,xi,yi,sigma);

    KS = gaussian_kernel(X,Y,xs,ys,sigma);

    KC = gaussian_kernel(X,Y,xc,yc,sigma);

    KT = gaussian_kernel(X,Y,xt,yt,sigma);

    % ---------------------------------
    % instability field
    % ---------------------------------

    F_instability = ...
        F_instability + ...
        (0.7*Psi(i) + 0.3*S(i)) ...
        * KI;

    % ---------------------------------
    % scaling field
    % ---------------------------------

    F_scaling = ...
        F_scaling + ...
        (0.5*D(i) + 0.5*Psi(i)) ...
        * KS;

    % ---------------------------------
    % collapse field
    % ---------------------------------

    F_collapse = ...
        F_collapse + ...
        (0.6*collapse_index(i) ...
        + 0.4*transition(i)) ...
        * KC;

    % ---------------------------------
    % transport field
    % ---------------------------------

    F_transport = ...
        F_transport + ...
        (0.5*transport(i) ...
        + 0.5*evolution(i)) ...
        * KT;

end

% =====================================================
% NORMALIZATION
% =====================================================

F_instability = normalize_field(F_instability);

F_scaling = normalize_field(F_scaling);

F_collapse = normalize_field(F_collapse);

F_transport = normalize_field(F_transport);

% engineering field from G6

F_engineering = ...
normalize_field(eng.UNIFIED);

% resize if needed

if size(F_engineering,1) ~= N

    F_engineering = imresize( ...
        F_engineering, ...
        [N N]);

end

% =====================================================
% FINAL MASTER ATLAS
% =====================================================

MASTER = ...
      0.25*F_instability ...
    + 0.20*F_scaling ...
    + 0.25*F_collapse ...
    + 0.15*F_transport ...
    + 0.15*F_engineering;

MASTER = normalize_field(MASTER);

% =====================================================
% FIGURE 1
% UNIFIED INSTABILITY LANDSCAPE
% =====================================================

figure;

surf(X,Y,F_instability, ...
'EdgeColor','none');

hold on;

contour3(X,Y,F_instability,18,'k');

xlabel('Topology-spectral organization');

ylabel('Conditioning-multiplicity');

zlabel('Instability intensity');

title('Unified Geometry-Instability Landscape');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/unified_instability_landscape.png');

% =====================================================
% FIGURE 2
% SCALING ORGANIZATION ATLAS
% =====================================================

figure;

surf(X,Y,F_scaling, ...
'EdgeColor','none');

hold on;

contour3(X,Y,F_scaling,18,'k');

xlabel('Dimensional organization');

ylabel('Instability amplification');

zlabel('Scaling intensity');

title('Scaling Organization Atlas');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/scaling_organization_atlas.png');

% =====================================================
% FIGURE 3
% COLLAPSE TRANSITION ATLAS
% =====================================================

figure;

surf(X,Y,F_collapse, ...
'EdgeColor','none');

hold on;

contour3(X,Y,F_collapse, ...
[0.25 0.50 0.75], ...
'k','LineWidth',2);

xlabel('Transition organization');

ylabel('Collapse organization');

zlabel('Collapse intensity');

title('Collapse Transition Atlas');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/collapse_transition_atlas.png');

% =====================================================
% FIGURE 4
% DYNAMIC MIGRATION GEOMETRY
% =====================================================

figure;

surf(X,Y,F_transport, ...
'EdgeColor','none');

hold on;

contour3(X,Y,F_transport,18,'k');

xlabel('Transport organization');

ylabel('Evolution organization');

zlabel('Migration intensity');

title('Dynamic Migration Geometry');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/dynamic_migration_geometry.png');

% =====================================================
% FIGURE 5
% ENGINEERING INTERPRETATION ATLAS
% =====================================================

figure;

surf(X,Y,F_engineering, ...
'EdgeColor','none');

hold on;

contour3(X,Y,F_engineering,20,'k');

xlabel('Engineering geometry coordinate');

ylabel('Engineering instability coordinate');

zlabel('Interpretation intensity');

title('Engineering Interpretation Atlas');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/engineering_interpretation_atlas.png');

% =====================================================
% FIGURE 6
% FINAL GENERALIZED GEOMETRY ATLAS
% =====================================================

figure;

surf(X,Y,MASTER, ...
'EdgeColor','none');

hold on;

contour3(X,Y,MASTER,24,'k');

xlabel('Unified geometry coordinate');

ylabel('Unified instability coordinate');

zlabel('Generalized instability field');

title('Final HD Generalized Geometry Atlas');

view(45,30);

camlight;
lighting phong;

grid on;
colorbar;

saveas(gcf, ...
'results/blockG/figures/final_generalized_geometry_atlas.png');

% =====================================================
% STORE
% =====================================================

atlas = struct();

atlas.F_instability = F_instability;

atlas.F_scaling = F_scaling;

atlas.F_collapse = F_collapse;

atlas.F_transport = F_transport;

atlas.F_engineering = F_engineering;

atlas.MASTER = MASTER;

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockG/final_generalized_geometry_atlas.mat', ...
'atlas');

fprintf('\n');
fprintf('=====================================\n');
fprintf('FINAL GENERALIZED ATLAS COMPLETE\n');
fprintf('=====================================\n');

fprintf('\nSaved:\n');

fprintf('results/blockG/final_generalized_geometry_atlas.mat\n');

fprintf('\nFigures saved to:\n');

fprintf('results/blockG/figures/\n');

end

% =====================================================
% GAUSSIAN KERNEL
% =====================================================

function K = gaussian_kernel(X,Y,x0,y0,sigma)

dx = X - x0;

dy = Y - y0;

r2 = dx.^2 + dy.^2;

K = exp(-r2/(2*sigma^2));

end

% =====================================================
% NORMALIZATION
% =====================================================

function y = normalize_field(x)

xmin = min(x(:));

xmax = max(x(:));

y = (x - xmin) ./ (xmax - xmin + eps);

end