function plot_master_geometry_validity_map()
% PLOT_MASTER_GEOMETRY_VALIDITY_MAP
%
% Block B:
% Unified geometry-validity synthesis figure
%
% Combines:
% - local curvature
% - topology
% - approximation regime
% - FORM error
%
% This is the main Block B summary figure.

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('MASTER GEOMETRY VALIDITY MAP\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S1 = load( ...
    'results/final/geometry_master_dataset.mat');

geometry_data = S1.geometry_master;

S2 = load( ...
    'results/final/phase_space_regimes.mat');

regimes = S2.regimes;

N = length(geometry_data);

% =====================================
% EXTRACT ARRAYS
% =====================================

gamma_vals = NaN(N,1);

topology_vals = NaN(N,1);

form_error_vals = NaN(N,1);

for i = 1:N

    gamma_vals(i) = ...
        geometry_data(i).gamma_max;

    topology_vals(i) = ...
        geometry_data(i).topology_index;

    form_error_vals(i) = ...
        geometry_data(i).form_error;

end

% =====================================
% HANDLE CONNECTED CASES
% =====================================

topology_vals(isnan(topology_vals)) = 0;

% =====================================
% REGIME LABEL VECTOR
% =====================================

regime_label = strings(N,1);

regime_label(regimes.asymptotic_valid) = ...
    "Asymptotic";

regime_label(regimes.curvature_dominated) = ...
    "Curvature";

regime_label(regimes.topology_dominated) = ...
    "Topology";

regime_label(regimes.catastrophic) = ...
    "Catastrophic";

% =====================================
% FIGURE
% =====================================

figure;

hold on;

% =====================================
% REGIME GROUPS
% =====================================

idx_asym = regime_label == "Asymptotic";

idx_curv = regime_label == "Curvature";

idx_topo = regime_label == "Topology";

idx_cat  = regime_label == "Catastrophic";

% =====================================
% SIZE SCALING
% =====================================

marker_size = 80 + 700 * form_error_vals;

% =====================================
% PLOT REGIMES
% =====================================

scatter( ...
    gamma_vals(idx_asym), ...
    topology_vals(idx_asym), ...
    marker_size(idx_asym), ...
    'filled');

scatter( ...
    gamma_vals(idx_curv), ...
    topology_vals(idx_curv), ...
    marker_size(idx_curv), ...
    'filled');

scatter( ...
    gamma_vals(idx_topo), ...
    topology_vals(idx_topo), ...
    marker_size(idx_topo), ...
    'filled');

scatter( ...
    gamma_vals(idx_cat), ...
    topology_vals(idx_cat), ...
    marker_size(idx_cat), ...
    'filled');

% =====================================
% LABELS
% =====================================

xlabel('\gamma_{max}');

ylabel('Topology Index');

title( ...
    'Unified Geometry Validity Map');

legend( ...
    'Asymptotic Valid', ...
    'Curvature Dominated', ...
    'Topology Dominated', ...
    'Catastrophic Breakdown', ...
    'Location', ...
    'best');

grid on;

% =====================================
% ANNOTATION
% =====================================

text( ...
    0.15, ...
    0.45, ...
    'Topology Fragmentation Region');

text( ...
    0.8, ...
    0.02, ...
    'Curvature-Dominated Regime');

% =====================================
% SAVE
% =====================================

if ~exist('results/final/report_assets','dir')
    mkdir('results/final/report_assets');
end

saveas( ...
    gcf, ...
    'results/final/report_assets/master_geometry_validity_map.png');

fprintf('\n');
fprintf('Master synthesis figure saved.\n');

end