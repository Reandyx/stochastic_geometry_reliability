function plot_hd_mpp_results()

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('F2/F3 — HD TOPOLOGY + MPP PLOTS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
    'results/blockF/high_dimensional/hd_mpp_study.mat');

results = S.results;

N = length(results);

% =====================================
% EXTRACT
% =====================================

dims = zeros(N,1);

mpp_count = zeros(N,1);

mpp_entropy = zeros(N,1);

mpp_separation = NaN(N,1);

form_error = zeros(N,1);

multi_error = zeros(N,1);

capture_single = zeros(N,1);

capture_multi = zeros(N,1);

topology_index = NaN(N,1);

for i = 1:N

    dims(i) = results(i).dim;

    mpp_count(i) = results(i).mpp_count;

    mpp_entropy(i) = results(i).mpp_entropy;

    mpp_separation(i) = ...
        results(i).mpp_separation;

    form_error(i) = ...
        results(i).form_error;

    multi_error(i) = ...
        results(i).multi_error;

    capture_single(i) = ...
        results(i).capture_single;

    capture_multi(i) = ...
        results(i).capture_multi;

    % =================================
    % TOPOLOGY EXTRACTION
    % =================================

    topo = results(i).topology;

    if isstruct(topo)

        if isfield(topo,'topology_index')

            topology_index(i) = ...
                topo.topology_index;

        else

            topology_index(i) = NaN;

        end

    else

        topology_index(i) = topo;

    end

end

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
% MPP COUNT
% =====================================

figure;

plot( ...
    dims, ...
    mpp_count, ...
    '-o', ...
    'LineWidth',2);

xlabel('Dimension');

ylabel('MPP Count');

title('Dimension vs MPP Count');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF23_mpp_count.png'));

% =====================================
% FIGURE 2
% MPP ENTROPY
% =====================================

figure;

plot( ...
    dims, ...
    mpp_entropy, ...
    '-o', ...
    'LineWidth',2);

xlabel('Dimension');

ylabel('MPP Entropy');

title('Dimension vs MPP Entropy');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF23_mpp_entropy.png'));

% =====================================
% FIGURE 3
% SEPARATION
% =====================================

valid_sep = ~isnan(mpp_separation);

figure;

plot( ...
    dims(valid_sep), ...
    mpp_separation(valid_sep), ...
    '-o', ...
    'LineWidth',2);

xlabel('Dimension');

ylabel('Mean MPP Separation');

title('Dimension vs MPP Separation');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF23_mpp_separation.png'));

% =====================================
% FIGURE 4
% FORM VS MULTIPOINT ERROR
% =====================================

figure;

plot( ...
    dims, ...
    form_error, ...
    '-o', ...
    'LineWidth',2);

hold on;

plot( ...
    dims, ...
    multi_error, ...
    '-s', ...
    'LineWidth',2);

xlabel('Dimension');

ylabel('Relative Error');

title('FORM vs Multipoint Error');

legend('FORM','MULTIPOINT');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF23_error_comparison.png'));

% =====================================
% FIGURE 5
% CAPTURE RATIO
% =====================================

figure;

plot( ...
    dims, ...
    capture_single, ...
    '-o', ...
    'LineWidth',2);

hold on;

plot( ...
    dims, ...
    capture_multi, ...
    '-s', ...
    'LineWidth',2);

xlabel('Dimension');

ylabel('Probability Capture');

title('Single vs Multipoint Capture');

legend('Single','Multipoint');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF23_capture.png'));

% =====================================
% FIGURE 6
% TOPOLOGY INDEX
% =====================================

valid_topology = ~isnan(topology_index);

figure;

plot( ...
    dims(valid_topology), ...
    topology_index(valid_topology), ...
    '-o', ...
    'LineWidth',2);

xlabel('Dimension');

ylabel('Topology Index');

title('Dimension vs Topology Fragmentation');

ylim([0 1]);

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF23_topology.png'));

% =====================================
% FIGURE 7
% 3D ATLAS
% =====================================

figure;

scatter3( ...
    dims, ...
    mpp_count, ...
    form_error, ...
    120, ...
    mpp_entropy, ...
    'filled');

xlabel('Dimension');

ylabel('MPP Count');

zlabel('FORM Error');

title('MPP Multiplicity Atlas');

colorbar;

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'figF23_mpp_atlas.png'));

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('F2/F3 PLOTS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved figures:\n');
fprintf('%s\n', save_dir);

end