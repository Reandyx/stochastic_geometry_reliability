function plot_geometry_correlations()
% PLOT_GEOMETRY_CORRELATIONS
%
% Block B visualization:
% geometry vs approximation behavior

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOTTING GEOMETRY CORRELATIONS\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S = load('results/final/geometry_dataset.mat');

geometry_data = S.dataset;

N = length(geometry_data);

% =====================================
% EXTRACT ARRAYS
% =====================================

gamma_vals      = NaN(N,1);
form_error_vals = NaN(N,1);
sorm_error_vals = NaN(N,1);

topology_vals   = NaN(N,1);

condH_vals      = NaN(N,1);
iteration_vals  = NaN(N,1);

for i = 1:N

    gamma_vals(i) = geometry_data(i).gamma_max;

    form_error_vals(i) = geometry_data(i).form_error;

    sorm_error_vals(i) = geometry_data(i).sorm_error;

    topology_vals(i) = geometry_data(i).topology_index;

    condH_vals(i) = geometry_data(i).cond_H;

    iteration_vals(i) = geometry_data(i).iterations;

end

% =====================================
% OUTPUT DIRECTORY
% =====================================

if ~exist('results/final/figures', 'dir')
    mkdir('results/final/figures');
end

% =====================================
% FIGURE 1
% gamma vs FORM error
% =====================================

figure;

scatter( ...
    gamma_vals, ...
    form_error_vals, ...
    80, ...
    'filled');

xlabel('\gamma_{max}');
ylabel('FORM Relative Error');

title('Local Curvature vs FORM Error');

grid on;

saveas(gcf, ...
    'results/final/figures/gamma_vs_form_error.png');

% =====================================
% FIGURE 2
% gamma vs SORM error
% =====================================

figure;

scatter( ...
    gamma_vals, ...
    sorm_error_vals, ...
    80, ...
    'filled');

xlabel('\gamma_{max}');
ylabel('SORM Relative Error');

title('Local Curvature vs SORM Error');

grid on;

saveas(gcf, ...
    'results/final/figures/gamma_vs_sorm_error.png');

% =====================================
% FIGURE 3
% topology vs FORM error
% =====================================

valid_topology = ...
    ~isnan(topology_vals);

figure;

scatter( ...
    topology_vals(valid_topology), ...
    form_error_vals(valid_topology), ...
    80, ...
    'filled');

xlabel('Topology Index');
ylabel('FORM Relative Error');

title('Topology vs FORM Error');

grid on;

saveas(gcf, ...
    'results/final/figures/topology_vs_form_error.png');

% =====================================
% FIGURE 4
% cond(H) vs iterations
% =====================================

figure;

scatter( ...
    condH_vals, ...
    iteration_vals, ...
    80, ...
    'filled');

xlabel('cond(H)');
ylabel('FORM Iterations');

title('Conditioning vs Convergence Effort');

grid on;

saveas(gcf, ...
    'results/final/figures/conditioning_vs_iterations.png');

fprintf('\n');
fprintf('Figures saved to:\n');
fprintf('results/final/figures/\n');

end