% =====================================================
% FILE:
% results/blockG/construct_instability_functional.m
%
% BLOCK G — G3
% Generalized Instability Functional
%
% PURPOSE:
% Constructs the unified instability
% organization functional:
%
% Psi = w1*T + w2*A + w3*K + ...
%
% where:
%
% T = topology fragmentation
% A = anisotropy
% K = conditioning escalation
% S = spectral collapse
% M = MPP multiplicity
% B = rare-event intensity
%
% =====================================================

function instability = construct_instability_functional()

clc;
close all;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK G — INSTABILITY FUNCTIONAL\n');
fprintf('=====================================\n');

% =====================================================
% OUTPUT DIRECTORY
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

fprintf('\nLoading datasets...\n');

S1 = load( ...
'results/blockF/high_dimensional/hd_rare_event_compression.mat');

S2 = load( ...
'results/blockF/high_dimensional/hd_unified_geometry_atlas.mat');

S3 = load( ...
'results/blockF/high_dimensional/hd_instability_organization.mat');

R5 = S1.results;

atlas = S2.results;

R7 = S3.results;

fprintf('Datasets loaded.\n');

% =====================================================
% INITIALIZATION
% =====================================================

instability = struct();

N = length(atlas);

Psi = NaN(N,1);

T = NaN(N,1);

A = NaN(N,1);

K = NaN(N,1);

S = NaN(N,1);

M = NaN(N,1);

B = NaN(N,1);

D = NaN(N,1);

RHO = NaN(N,1);

% =====================================================
% EXTRACT DESCRIPTORS
% =====================================================

fprintf('\nExtracting instability descriptors...\n');

for i = 1:N

    row = atlas(i);

    D(i) = row.dim;

    RHO(i) = row.rho;

    % -------------------------------------
    % TOPOLOGY
    % -------------------------------------

    T(i) = row.topology_index;

    % -------------------------------------
    % ANISOTROPY
    % -------------------------------------

    if isfield(row,'anisotropy')

        A(i) = row.anisotropy;

    else

        A(i) = NaN;

    end

    % -------------------------------------
    % CONDITIONING
    % -------------------------------------

    condH = row.cond_H;

    if isnan(condH) || condH <= 0

        K(i) = 0;

    else

        K(i) = log10(condH);

    end

    % -------------------------------------
    % SPECTRAL COLLAPSE
    % -------------------------------------

    S(i) = row.spectral_ratio;

    % -------------------------------------
    % BETA
    % -------------------------------------

    if isfield(row,'beta_target')

        B(i) = row.beta_target;

    else

        B(i) = 0;

    end

    % -------------------------------------
    % MATCH MPP COUNT
    % -------------------------------------

    idx = find( ...
        [R5.dim] == row.dim, ...
        1);

    if ~isempty(idx)

        M(i) = R5(idx).mpp_count;

    else

        M(i) = NaN;

    end

end

% =====================================================
% NORMALIZATION
% =====================================================

fprintf('Normalizing descriptors...\n');

Tn = normalize_vector(T);

An = normalize_vector(A);

Kn = normalize_vector(K);

Sn = normalize_vector(S);

Mn = normalize_vector(M);

Bn = normalize_vector(B);

% =====================================================
% WEIGHTS
% =====================================================

fprintf('Constructing weighted instability field...\n');

w = [1 1 1 1 1 1];

w = w / sum(w);

% =====================================================
% INSTABILITY FUNCTIONAL
% =====================================================

Psi = ...
      w(1)*Tn ...
    + w(2)*An ...
    + w(3)*Kn ...
    + w(4)*Sn ...
    + w(5)*Mn ...
    + w(6)*Bn;

% =====================================================
% REGIME CLASSIFICATION
% =====================================================

regime = strings(N,1);

regime_id = zeros(N,1);

for i = 1:N

    if Psi(i) < 0.25

        regime(i) = "STABLE";

        regime_id(i) = 1;

    elseif Psi(i) < 0.50

        regime(i) = "COMPRESSED";

        regime_id(i) = 2;

    elseif Psi(i) < 0.75

        regime(i) = "PRECURSOR";

        regime_id(i) = 3;

    else

        regime(i) = "COLLAPSE";

        regime_id(i) = 4;

    end

end

% =====================================================
% STORE
% =====================================================

instability.Psi = Psi;

instability.T = T;
instability.A = A;
instability.K = K;
instability.S = S;
instability.M = M;
instability.B = B;

instability.Tn = Tn;
instability.An = An;
instability.Kn = Kn;
instability.Sn = Sn;
instability.Mn = Mn;
instability.Bn = Bn;

instability.weights = w;

instability.dim = D;

instability.rho = RHO;

instability.regime = regime;

instability.regime_id = regime_id;

% =====================================================
% FIGURE 1
% PSI SURFACE
% =====================================================

figure;

scatter3( ...
    D, ...
    RHO, ...
    Psi, ...
    140, ...
    Psi, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('\Psi');

title('Generalized Instability Functional');

grid on;
view(45,30);

saveas(gcf, ...
'results/blockG/figures/psi_surface.png');

% =====================================================
% FIGURE 2
% REGIME MAP
% =====================================================

figure;

gscatter( ...
    D, ...
    Psi, ...
    regime);

xlabel('Dimension');

ylabel('\Psi');

title('Instability Regime Organization');

grid on;

saveas(gcf, ...
'results/blockG/figures/regime_map.png');

% =====================================================
% FIGURE 3
% TOPOLOGY-SPECTRAL ORGANIZATION
% =====================================================

figure;

scatter( ...
    T, ...
    S, ...
    160, ...
    Psi, ...
    'filled');

xlabel('Topology fragmentation');

ylabel('Spectral collapse');

title('Topology-Spectral Instability Organization');

colorbar;

grid on;

saveas(gcf, ...
'results/blockG/figures/topology_spectral_map.png');

% =====================================================
% FIGURE 4
% INSTABILITY CORRIDORS
% =====================================================

figure;

scatter3( ...
    T, ...
    S, ...
    K, ...
    160, ...
    Psi, ...
    'filled');

xlabel('Topology');

ylabel('Spectral');

zlabel('Conditioning');

title('Instability Corridor Organization');

colorbar;

grid on;
view(45,30);

saveas(gcf, ...
'results/blockG/figures/instability_corridors.png');

% =====================================================
% FIGURE 5
% COLLAPSE BOUNDARY
% =====================================================

figure;

scatter( ...
    Psi, ...
    instability.Sn, ...
    160, ...
    regime_id, ...
    'filled');

hold on;

xline(0.25,'k--','LineWidth',2);
xline(0.50,'k--','LineWidth',2);
xline(0.75,'k--','LineWidth',2);

xlabel('\Psi');

ylabel('Spectral collapse');

title('Collapse Boundary Organization');

colorbar;

grid on;

saveas(gcf, ...
'results/blockG/figures/collapse_boundaries.png');

% =====================================================
% FIGURE 6
% UNIFIED INSTABILITY ATLAS
% =====================================================

figure;

scatter3( ...
    Tn + Sn, ...
    Kn + Mn, ...
    Psi, ...
    180, ...
    regime_id, ...
    'filled');

xlabel('Fragmentation-Compression');

ylabel('Conditioning-Multiplicity');

zlabel('\Psi');

title('Unified Instability Atlas');

grid on;
view(45,30);

colorbar;

saveas(gcf, ...
'results/blockG/figures/unified_instability_atlas.png');

% =====================================================
% SUMMARY
% =====================================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('INSTABILITY FUNCTIONAL COMPLETE\n');
fprintf('=====================================\n');

fprintf('States analyzed = %d\n', N);

fprintf('\nRegime distribution:\n');

fprintf('Stable       : %d\n', ...
    sum(regime_id==1));

fprintf('Compressed   : %d\n', ...
    sum(regime_id==2));

fprintf('Precursor    : %d\n', ...
    sum(regime_id==3));

fprintf('Collapse     : %d\n', ...
    sum(regime_id==4));

% =====================================================
% SAVE
% =====================================================

save( ...
'results/blockG/instability_functional.mat', ...
'instability');

fprintf('\nSaved:\n');

fprintf('results/blockG/instability_functional.mat\n');

fprintf('\nFigures saved to:\n');

fprintf('results/blockG/figures/\n');

end

% =====================================================
% NORMALIZATION FUNCTION
% =====================================================

function y = normalize_vector(x)

xmin = min(x(~isnan(x)));

xmax = max(x(~isnan(x)));

if xmax - xmin < eps

    y = zeros(size(x));

else

    y = (x - xmin) ./ (xmax - xmin);

end

y(isnan(y)) = 0;

end