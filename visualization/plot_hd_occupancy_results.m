function plot_hd_occupancy_results()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F4 — HD OCCUPANCY PLOTS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
    'results/blockF/high_dimensional/hd_occupancy_sparsity.mat');

results = S.results;

N = length(results);

% =====================================
% EXTRACT
% =====================================

dims = [results.dim]';

rho = [results.rho]';

entropy = [results.occupancy_entropy]';

anisotropy = [results.occupancy_anisotropy]';

spectral_ratio = [results.spectral_ratio]';

sparsity = [results.sparsity_index]';

compression = [results.corridor_compression]';

cov_spec_entropy = ...
    [results.covariance_spectral_entropy]';

spectral_collapse = ...
    [results.spectral_collapse_index]';

effective_rank = ...
    [results.effective_rank]';

cluster_count = [results.cluster_count]';

cluster_entropy = [results.cluster_entropy]';

cluster_sep = [results.cluster_separation]';

% =====================================
% OUTPUT DIRECTORY
% =====================================

save_dir = ...
    'results/blockF/high_dimensional/figures';

if ~exist(save_dir,'dir')

    mkdir(save_dir);

end

% =====================================
% FIGURE 1
% ENTROPY SURFACE
% =====================================

figure;

scatter3( ...
    dims, ...
    rho, ...
    entropy, ...
    120, ...
    entropy, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('Occupancy Entropy');

title('Occupancy Entropy Scaling');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_entropy_surface.png'));

% =====================================
% FIGURE 2
% ANISOTROPY
% =====================================

figure;

scatter3( ...
    dims, ...
    rho, ...
    anisotropy, ...
    120, ...
    anisotropy, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('Anisotropy');

title('Occupancy Anisotropy');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_anisotropy.png'));

% =====================================
% FIGURE 3
% SPECTRAL RATIO
% =====================================

figure;

scatter3( ...
    dims, ...
    rho, ...
    spectral_ratio, ...
    120, ...
    spectral_ratio, ...
    'filled');

set(gca,'ZScale','log');

xlabel('Dimension');

ylabel('\rho');

zlabel('Spectral Ratio');

title('Spectral Collapse');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_spectral_ratio.png'));

% =====================================
% FIGURE 4
% SPARSITY INDEX
% =====================================

figure;

scatter3( ...
    dims, ...
    rho, ...
    sparsity, ...
    120, ...
    sparsity, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('Sparsity Index');

title('Occupancy Sparsity');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_sparsity.png'));

% =====================================
% FIGURE 5
% CORRIDOR COMPRESSION
% =====================================

figure;

scatter3( ...
    dims, ...
    rho, ...
    compression, ...
    120, ...
    compression, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('Compression');

title('Failure Corridor Compression');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_corridor_compression.png'));

% =====================================
% FIGURE 6
% COVARIANCE SPECTRAL ENTROPY
% =====================================

figure;

scatter3( ...
    dims, ...
    rho, ...
    cov_spec_entropy, ...
    140, ...
    cov_spec_entropy, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('Covariance Spectral Entropy');

title('Spectral Entropy Collapse');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_covariance_spectral_entropy.png'));

% =====================================
% FIGURE 7
% EFFECTIVE RANK COLLAPSE
% =====================================

figure;

scatter3( ...
    dims, ...
    rho, ...
    effective_rank, ...
    140, ...
    effective_rank, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('Effective Rank');

title('Effective Geometry Rank');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_effective_rank.png'));

% =====================================
% FIGURE 8
% CLUSTER SEPARATION
% =====================================

figure;

scatter3( ...
    dims, ...
    rho, ...
    cluster_sep, ...
    120, ...
    cluster_sep, ...
    'filled');

xlabel('Dimension');

ylabel('\rho');

zlabel('Cluster Separation');

title('Fragment Separation');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_cluster_separation.png'));

% =====================================
% FIGURE 9
% UNIFIED ATLAS
% =====================================

figure;

scatter3( ...
    anisotropy, ...
    spectral_ratio, ...
    compression, ...
    140, ...
    dims, ...
    'filled');

xlabel('Anisotropy');

ylabel('Spectral Ratio');

zlabel('Compression');

title('Unified Occupancy Geometry Atlas');

grid on;

colorbar;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF4_unified_atlas.png'));

fprintf('\n');
fprintf('=====================================\n');
fprintf('F4 PLOTS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved figures:\n');
fprintf('%s\n', save_dir);

end