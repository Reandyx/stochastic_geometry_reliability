function plot_geometry_phase_space()
% PLOT_GEOMETRY_PHASE_SPACE
%
% Block B:
% Geometry validity landscape
%
% x-axis:
%   local curvature (gamma)
%
% y-axis:
%   topology index
%
% color:
%   FORM relative error

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('PLOTTING GEOMETRY PHASE SPACE\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S = load('results/final/geometry_master_dataset.mat');

geometry_data = S.geometry_master;

N = length(geometry_data);

% =====================================
% EXTRACT ARRAYS
% =====================================

gamma_vals      = NaN(N,1);
topology_vals   = NaN(N,1);

form_error_vals = NaN(N,1);

geometry_class = strings(N,1);

for i = 1:N

    gamma_vals(i) = geometry_data(i).gamma_max;

    topology_vals(i) = geometry_data(i).topology_index;

    form_error_vals(i) = geometry_data(i).form_error;

    geometry_class(i) = string( ...
        geometry_data(i).geometry_class);

end

% =====================================
% HANDLE NaN TOPOLOGY
% =====================================
%
% Connected/local problems currently
% have NaN topology.
%
% Interpret them as:
%
% topology_index = 0
%

topology_vals(isnan(topology_vals)) = 0;

% =====================================
% OUTPUT DIRECTORY
% =====================================

if ~exist('results/final/figures', 'dir')
    mkdir('results/final/figures');
end

% =====================================
% MAIN PHASE SPACE FIGURE
% =====================================

figure;

error_color = log10(1 + form_error_vals);

scatter( ...
    gamma_vals, ...
    topology_vals, ...
    120, ...
    error_color, ...
    'filled');

xlabel('\gamma_{max}');
ylabel('Topology Index');

title('Geometry Phase Space: FORM Error Landscape');

cb = colorbar;
ylabel(cb, 'log_{10}(1 + FORM Relative Error)');

grid on;

saveas(gcf, ...
    'results/final/figures/geometry_phase_space.png');

% =====================================
% CLASSIFICATION OVERLAY
% =====================================

figure;

hold on;

idx_linear = geometry_class == "linear";
idx_mod    = geometry_class == "moderate_curvature";
idx_high   = geometry_class == "high_curvature";
idx_disc   = geometry_class == "disconnected";

scatter( ...
    gamma_vals(idx_linear), ...
    topology_vals(idx_linear), ...
    100, ...
    'filled');

scatter( ...
    gamma_vals(idx_mod), ...
    topology_vals(idx_mod), ...
    100, ...
    'filled');

scatter( ...
    gamma_vals(idx_high), ...
    topology_vals(idx_high), ...
    100, ...
    'filled');

scatter( ...
    gamma_vals(idx_disc), ...
    topology_vals(idx_disc), ...
    150, ...
    'filled');

xlabel('\gamma_{max}');
ylabel('Topology Index');

title('Geometry Classification Phase Space');

legend( ...
    'Linear', ...
    'Moderate Curvature', ...
    'High Curvature', ...
    'Disconnected', ...
    'Location', ...
    'best');

grid on;

saveas(gcf, ...
    'results/final/figures/geometry_phase_space_classes.png');

fprintf('\n');
fprintf('Phase-space figures saved to:\n');
fprintf('results/final/figures/\n');

end