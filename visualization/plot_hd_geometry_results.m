function plot_hd_geometry_results()
% PLOT_HD_GEOMETRY_RESULTS
%
% BLOCK F:
% High-dimensional geometry visualization
%
% Uses:
% results/blockF/high_dimensional/hd_geometry_study.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK F — HD GEOMETRY PLOTS\n');
fprintf('=====================================\n');

% =====================================
% LOAD
% =====================================

S = load( ...
    'results/blockF/high_dimensional/hd_geometry_study.mat');

study = S.study;

N = length(study);

% =====================================
% EXTRACT
% =====================================

dims = zeros(N,1);

form_error = zeros(N,1);

entropy = zeros(N,1);

dispersion = zeros(N,1);

condH = zeros(N,1);

converged = zeros(N,1);

Pf_FORM = zeros(N,1);

Pf_MCS = zeros(N,1);

for i = 1:N

    dims(i) = study(i).dim;

    form_error(i) = study(i).form_error;

    entropy(i) = study(i).failure_entropy;

    dispersion(i) = ...
        study(i).failure_dispersion;

    condH(i) = study(i).cond_H;

    converged(i) = study(i).converged;

    Pf_FORM(i) = study(i).Pf_FORM;

    Pf_MCS(i) = study(i).Pf_MCS;

end

% =====================================
% OUTPUT DIRECTORY
% =====================================

save_dir = ...
    'results/blockF/high_dimensional/figures';

if ~exist(save_dir, 'dir')
    mkdir(save_dir);
end

% =====================================
% FIGURE 1
% FORM ERROR
% =====================================

figure;

plot( ...
    dims, ...
    form_error, ...
    '-o', ...
    'LineWidth', 2);

xlabel('Dimension');

ylabel('FORM Relative Error');

title('Dimension vs FORM Error');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'fig1_form_error.png'));

% =====================================
% FIGURE 2
% FAILURE ENTROPY
% =====================================

figure;

plot( ...
    dims, ...
    entropy, ...
    '-o', ...
    'LineWidth', 2);

xlabel('Dimension');

ylabel('Failure Entropy');

title('Dimension vs Failure Entropy');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'fig2_failure_entropy.png'));

% =====================================
% FIGURE 3
% FAILURE DISPERSION
% =====================================

figure;

plot( ...
    dims, ...
    dispersion, ...
    '-o', ...
    'LineWidth', 2);

xlabel('Dimension');

ylabel('Failure Dispersion');

title('Dimension vs Failure Dispersion');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'fig3_failure_dispersion.png'));

% =====================================
% FIGURE 4
% ENTROPY VS FORM ERROR
% =====================================

figure;

scatter( ...
    entropy, ...
    form_error, ...
    100, ...
    dims, ...
    'filled');

colorbar;

xlabel('Failure Entropy');

ylabel('FORM Relative Error');

title('Entropy vs FORM Error');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'fig4_entropy_vs_error.png'));

% =====================================
% FIGURE 5
% CONDITIONING
% =====================================

figure;

semilogy( ...
    dims, ...
    condH, ...
    '-o', ...
    'LineWidth', 2);

xlabel('Dimension');

ylabel('cond(H)');

title('Dimension vs Hessian Conditioning');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'fig5_conditioning.png'));

% =====================================
% FIGURE 6
% FAILURE PROBABILITY COMPARISON
% =====================================

figure;

plot( ...
    dims, ...
    Pf_FORM, ...
    '-o', ...
    'LineWidth', 2);

hold on;

plot( ...
    dims, ...
    Pf_MCS, ...
    '-s', ...
    'LineWidth', 2);

xlabel('Dimension');

ylabel('Failure Probability');

title('FORM vs MCS');

legend('FORM','MCS');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'fig6_pf_comparison.png'));

% =====================================
% FIGURE 7
% CONVERGENCE
% =====================================

figure;

stairs( ...
    dims, ...
    converged, ...
    'LineWidth', 2);

ylim([-0.1 1.1]);

xlabel('Dimension');

ylabel('Converged');

title('FORM Convergence vs Dimension');

grid on;

saveas(gcf, ...
    fullfile(save_dir, ...
    'fig7_convergence.png'));

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('HD GEOMETRY PLOTS COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved figures:\n');
fprintf('%s\n', save_dir);

end