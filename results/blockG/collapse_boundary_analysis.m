% =====================================================
% FILE:
% results/blockG/collapse_boundary_analysis.m
%
% BLOCK G — G4
% Collapse Boundary Theory
%
% PURPOSE:
% Formalizes:
% - collapse boundaries
% - precursor corridors
% - instability transition surfaces
% - catastrophic distance organization
%
% IMPORTANT:
% "Phase" terminology is geometric/
% organizational — NOT thermodynamic.
%
% =====================================================

function collapse = collapse_boundary_analysis()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK G — COLLAPSE BOUNDARY THEORY\n');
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

fprintf('\nLoading instability datasets...\n');

S1 = load( ...
'results/blockG/instability_functional.mat');

instability = S1.instability;

Psi = instability.Psi;

T = instability.Tn;

S = instability.Sn;

K = instability.Kn;

M = instability.Mn;

B = instability.Bn;

D = instability.dim;

RHO = instability.rho;

regime_id = instability.regime_id;

fprintf('Datasets loaded.\n');

% =====================================================
% CRITICAL THRESHOLDS
% =====================================================

fprintf('\nConstructing collapse thresholds...\n');

Psi_stable      = 0.25;
Psi_compressed  = 0.50;
Psi_precursor   = 0.75;

% =====================================================
% DISTANCE TO COLLAPSE
% =====================================================

fprintf('Computing catastrophic distance field...\n');

dc = abs(Psi - Psi_precursor);

% signed distance

dc_signed = Psi - Psi_precursor;

% =====================================================
% PRECURSOR CORRIDOR
% =====================================================

fprintf('Extracting precursor corridors...\n');

precursor_mask = ...
    Psi >= 0.50 & Psi < 0.75;

collapse_mask = ...
    Psi >= 0.75;

stable_mask = ...
    Psi < 0.25;

compressed_mask = ...
    Psi >= 0.25 & Psi < 0.50;

% corridor intensity

corridor_intensity = ...
    exp(-8*abs(Psi - 0.625));

% =====================================================
% TRANSITION MANIFOLD
% =====================================================

fprintf('Constructing transition manifolds...\n');

transition_potential = ...
      0.35*T ...
    + 0.35*S ...
    + 0.20*K ...
    + 0.10*M;

% =====================================================
% COLLAPSE ORGANIZATION INDEX
% =====================================================

collapse_index = ...
      0.40*Psi ...
    + 0.30*S ...
    + 0.20*K ...
    + 0.10*T;

% =====================================================
% STORE
% =====================================================

collapse = struct();

collapse.Psi = Psi;

collapse.dc = dc;

collapse.dc_signed = dc_signed;

collapse.transition_potential = ...
    transition_potential;

collapse.collapse_index = ...
    collapse_index;

collapse.precursor_mask = ...
    precursor_mask;

collapse.collapse_mask = ...
    collapse_mask;

collapse.stable_mask = ...
    stable_mask;

collapse.compressed_mask = ...
    compressed_mask;

collapse.corridor_intensity = ...
    corridor_intensity;

collapse.dim = D;

collapse.rho = RHO;

% =====================================================
% FIGURE 1
% COLLAPSE BOUNDARY SURFACE
% =====================================================

figure;

scatter3( ...
    D, ...
    RHO, ...
    Psi, ...
    180, ...
    collapse_index, ...
    'filled');

hold on;

zplane = ones(size(D))*Psi_precursor;

mesh( ...
    unique(D), ...
    unique(RHO), ...
    Psi_precursor*ones( ...
    length(unique(RHO)), ...
    length(unique(D))), ...
    'EdgeColor','k', ...
    'FaceAlpha',0.15);

xlabel('Dimension');

ylabel('\rho');

zlabel('\Psi');

title('Collapse Boundary Surface');

grid on;
view(45,30);

colorbar;

saveas(gcf, ...
'results/blockG/figures/collapse_boundary_surface.png');

% =====================================================
% FIGURE 2
% PRECURSOR CORRIDORS
% =====================================================

figure;

scatter( ...
    transition_potential, ...
    Psi, ...
    180, ...
    corridor_intensity, ...
    'filled');

hold on;

yline(Psi_compressed,'k--','LineWidth',2);

yline(Psi_precursor,'r--','LineWidth',2);

xlabel('Transition potential');

ylabel('\Psi');

title('Precursor Corridor Organization');

grid on;

colorbar;

saveas(gcf, ...
'results/blockG/figures/precursor_corridors.png');

% =====================================================
% FIGURE 3
% CATASTROPHIC DISTANCE FIELD
% =====================================================

figure;

scatter3( ...
    T, ...
    S, ...
    dc, ...
    180, ...
    dc_signed, ...
    'filled');

xlabel('Topology');

ylabel('Spectral collapse');

zlabel('Distance to collapse');

title('Catastrophic Distance Field');

grid on;
view(45,30);

colorbar;

saveas(gcf, ...
'results/blockG/figures/catastrophic_distance.png');

% =====================================================
% FIGURE 4
% COLLAPSE REGIME STRUCTURE
% =====================================================

figure;

gscatter( ...
    transition_potential, ...
    collapse_index, ...
    regime_id);

xlabel('Transition potential');

ylabel('Collapse index');

title('Collapse Regime Structure');

grid on;

saveas(gcf, ...
'results/blockG/figures/collapse_regime_structure.png');

% =====================================================
% FIGURE 5
% INSTABILITY CORRIDOR FIELD
% =====================================================

figure;

scatter3( ...
    T + S, ...
    K + M, ...
    Psi, ...
    220, ...
    corridor_intensity, ...
    'filled');

xlabel('Fragmentation-Compression');

ylabel('Conditioning-Multiplicity');

zlabel('\Psi');

title('Instability Corridor Field');

grid on;
view(45,30);

colorbar;

saveas(gcf, ...
'results/blockG/figures/instability_corridor_field.png');

% =====================================================
% FIGURE 6
% COLLAPSE TRANSITION MAP
% =====================================================

figure;

scatter3( ...
    D, ...
    transition_potential, ...
    collapse_index, ...
    220, ...
    regime_id, ...
    'filled');

xlabel('Dimension');

ylabel('Transition potential');

zlabel('Collapse index');

title('Collapse Transition Organization');

grid on;
view(45,30);

colorbar;

saveas(gcf, ...
'results/blockG/figures/collapse_transition_map.png');

% =====================================================
% FIGURE 7
% PRECURSOR / COLLAPSE SEPARATION
% =====================================================

figure;

hold on;

scatter( ...
    Psi(stable_mask), ...
    collapse_index(stable_mask), ...
    120, ...
    'filled');

scatter( ...
    Psi(compressed_mask), ...
    collapse_index(compressed_mask), ...
    120, ...
    'filled');

scatter( ...
    Psi(precursor_mask), ...
    collapse_index(precursor_mask), ...
    160, ...
    'filled');

scatter( ...
    Psi(collapse_mask), ...
    collapse_index(collapse_mask), ...
    220, ...
    'filled');

xline(Psi_stable,'k--','LineWidth',2);

xline(Psi_compressed,'k--','LineWidth',2);

xline(Psi_precursor,'r--','LineWidth',2);

xlabel('\Psi');

ylabel('Collapse index');

title('Precursor-Collapse Separation');

legend( ...
    'Stable', ...
    'Compressed', ...
    'Precursor', ...
    'Collapse', ...
    'Location','best');

grid on;

saveas(gcf, ...
'results/blockG/figures/precursor_collapse_separation.png');

% =====================================================
% FIGURE 8
% UNIFIED COLLAPSE ATLAS
% =====================================================

figure;

scatter3( ...
    transition_potential, ...
    collapse_index, ...
    Psi, ...
    240, ...
    dc_signed, ...
    'filled');

xlabel('Transition potential');

ylabel('Collapse index');

zlabel('\Psi');

title('Unified Collapse Boundary Atlas');

grid on;
view(45,30);

colorbar;

saveas(gcf, ...
'results/blockG/figures/unified_collapse_atlas.png');

% =====================================================
% SUMMARY
% =====================================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('COLLAPSE BOUNDARY ANALYSIS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Total states analyzed = %d\n', ...
    length(Psi));

fprintf('\nRegime counts:\n');

fprintf('Stable       : %d\n', ...
    sum(stable_mask));

fprintf('Compressed   : %d\n', ...
    sum(compressed_mask));

fprintf('Precursor    : %d\n', ...
    sum(precursor_mask));

fprintf('Collapse     : %d\n', ...
    sum(collapse_mask));

fprintf('\nMean collapse index = %.4f\n', ...
    mean(collapse_index));

fprintf('Mean precursor intensity = %.4f\n', ...
    mean(corridor_intensity));

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockG/collapse_boundary_analysis.mat', ...
'collapse');

fprintf('\nSaved:\n');

fprintf('results/blockG/collapse_boundary_analysis.mat\n');

fprintf('\nFigures saved to:\n');

fprintf('results/blockG/figures/\n');

end