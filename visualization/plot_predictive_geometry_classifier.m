function plot_predictive_geometry_classifier()
% PLOT_PREDICTIVE_GEOMETRY_CLASSIFIER
%
% Block D:
% Predictive geometry-validity visualization
%
% Constructs:
% - soft regime probability maps
% - predictive geometry score fields
% - confidence landscapes
% - predictive validity organization
%
% Uses:
% results/final/predictive_geometry_classifier.mat
% results/final/geometry_occupancy.mat
% results/final/geometry_regime_envelopes.mat
% results/final/blockD_geometryDB.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK D — PREDICTIVE VISUALIZATION\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATA
% =====================================

S1 = load( ...
    'results/final/predictive_geometry_classifier.mat');

S2 = load( ...
    'results/final/geometry_occupancy.mat');

S3 = load( ...
    'results/final/geometry_regime_envelopes.mat');

S4 = load( ...
    'results/final/blockD_geometryDB.mat');

C = S1.classifier;

O = S2.occupancy;

E = S3.envelopes;

geometryDB = S4.geometryDB;

% =====================================
% PREDICTIVE VARIABLES
% =====================================

prediction = C.prediction(:);

confidence = C.confidence(:);

predictive_score = C.predictive_score(:);

soft_class = C.soft_classification;

% =====================================
% MATCH VALID CLASSIFIED STATES
% =====================================

gamma_all = [geometryDB.gamma_max]';

topology_all = [geometryDB.topology_index]';

form_error_all = [geometryDB.form_error]';

regime_all = [geometryDB.regime_id]';

topology_all(isnan(topology_all)) = 0;

% =====================================
% EXACT SAME FILTER AS CLASSIFIER
% =====================================

valid_classifier = ...
    ~isnan(gamma_all) & ...
    ~isnan(form_error_all);

gamma = gamma_all(valid_classifier);

topology = topology_all(valid_classifier);

regime_id = regime_all(valid_classifier);

% =====================================
% GRID
% =====================================

GG = O.GG;
TT = O.TT;

% =====================================
% REMOVE DUPLICATE PHASE STATES
% =====================================

XY = [gamma topology];

[XY_unique, ia, ~] = unique( ...
    XY, ...
    'rows');

gamma_u = XY_unique(:,1);

topology_u = XY_unique(:,2);

confidence_u = confidence(ia);

score_u = predictive_score(ia);

prediction_u = prediction(ia);

% =====================================
% INTERPOLATED FIELDS
% =====================================

fprintf('Constructing predictive fields...\n');

confidence_interp = scatteredInterpolant( ...
    gamma_u, ...
    topology_u, ...
    confidence_u, ...
    'natural', ...
    'nearest');

confidence_map = confidence_interp(GG, TT);

score_interp = scatteredInterpolant( ...
    gamma_u, ...
    topology_u, ...
    score_u, ...
    'natural', ...
    'nearest');

score_map = score_interp(GG, TT);

prediction_interp = scatteredInterpolant( ...
    gamma_u, ...
    topology_u, ...
    prediction_u, ...
    'nearest', ...
    'nearest');

prediction_map = prediction_interp(GG, TT);

prediction_map = ...
    imgaussfilt(prediction_map,1);

% =====================================
% SOFT REGIME MAPS
% =====================================

fprintf('Constructing soft regime landscapes...\n');

soft_maps = struct();

for r = 1:4

    p_r = soft_class(:,r);

    p_r_u = p_r(ia);

    interp_r = scatteredInterpolant( ...
        gamma_u, ...
        topology_u, ...
        p_r_u, ...
        'natural', ...
        'nearest');

    soft_maps(r).map = ...
        interp_r(GG, TT);

end

% =====================================
% FIGURE SETTINGS
% =====================================

set(groot,'defaultAxesFontSize',12);

regime_names = { ...
    'Asymptotic', ...
    'Curvature', ...
    'Topology', ...
    'Catastrophic'};

% =====================================
% FIGURE 1
% SOFT REGIME PROBABILITIES
% =====================================

figure;

for r = 1:4

    % ---------------------------------
    % Smooth probability field
    % ---------------------------------

    soft_maps(r).map = ...
        imgaussfilt(soft_maps(r).map,1);

    subplot(2,2,r);

    imagesc( ...
        O.gamma_grid, ...
        O.topology_grid, ...
        soft_maps(r).map);

    axis xy;

    hold on;

    % ---------------------------------
    % Main contours
    % ---------------------------------

    contour( ...
        GG, TT, ...
        soft_maps(r).map, ...
        6, ...
        'k', ...
        'LineWidth', 1);

    % ---------------------------------
    % Dominant probability contour
    % ---------------------------------

    contour( ...
        GG, TT, ...
        soft_maps(r).map, ...
        [0.5 0.5], ...
        'k--', ...
        'LineWidth', 2);

    % ---------------------------------
    % Actual geometry states
    % ---------------------------------

    scatter( ...
        gamma, ...
        topology, ...
        15, ...
        'k', ...
        'filled');

    xlabel('\gamma_{max}');

    ylabel('Topology index');

    title([ ...
        regime_names{r}, ...
        ' Probability']);

    colormap(parula);

    colorbar;

    grid on;

end

sgtitle('Soft Predictive Regime Organization');

% =====================================
% FIGURE 2
% PREDICTIVE GEOMETRY SCORE
% =====================================

figure;

% ---------------------------------
% Smooth predictive field
% ---------------------------------

score_map = imgaussfilt(score_map,2);

surf( ...
    GG, ...
    TT, ...
    score_map, ...
    'EdgeColor', 'none');

shading interp;

alpha(0.9);

hold on;

% ---------------------------------
% Main contours
% ---------------------------------

contour3( ...
    GG, TT, ...
    score_map, ...
    6, ...
    'k', ...
    'LineWidth', 1);

% ---------------------------------
% Instability ridges
% ---------------------------------

contour3( ...
    GG, TT, ...
    score_map, ...
    [0.4 0.5], ...
    'r', ...
    'LineWidth', 2);

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('Predictive geometry score');

title('Predictive Geometry Instability Landscape');

colormap(turbo);

colorbar;

view(45,30);

grid on;

% =====================================
% FIGURE 3
% CLASSIFICATION CONFIDENCE FIELD
% =====================================

figure;

% ---------------------------------
% Smooth confidence field
% ---------------------------------

confidence_map = ...
    imgaussfilt(confidence_map,1.5);

% ---------------------------------
% Emphasize low-confidence corridors
% ---------------------------------

confidence_plot = ...
    confidence_map.^3;

confidence_plot = ...
    imgaussfilt(confidence_plot,1);

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    confidence_plot);

axis xy;

hold on;

% ---------------------------------
% Main contours
% ---------------------------------

contour( ...
    GG, TT, ...
    confidence_map, ...
    6, ...
    'k', ...
    'LineWidth', 1);

% ---------------------------------
% Fuzzy transition overlay
% ---------------------------------

contour( ...
    GG, TT, ...
    double(E.fuzzy_transition), ...
    [1 1], ...
    'r', ...
    'LineWidth', 2);

% ---------------------------------
% Actual geometry states
% ---------------------------------

scatter( ...
    gamma, ...
    topology, ...
    15, ...
    'k', ...
    'filled');

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Predictive Confidence Field');

colormap(parula);

colorbar;

grid on;

% =====================================
% FIGURE 4
% PREDICTIVE REGIME MAP
% =====================================

figure;

% ---------------------------------
% Fade sparse occupancy regions
% ---------------------------------

prediction_plot = prediction_map;

prediction_plot( ...
    O.density_map < 0.2) = NaN;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    prediction_plot);

axis xy;

hold on;

% ---------------------------------
% Regime contours
% ---------------------------------

contour( ...
    GG, TT, ...
    score_map, ...
    6, ...
    'k', ...
    'LineWidth', 1);

% ---------------------------------
% Occupancy contours
% ---------------------------------

contour( ...
    GG, TT, ...
    O.density_map, ...
    5, ...
    'w', ...
    'LineWidth', 1.5);

% ---------------------------------
% Actual geometry states
% ---------------------------------

scatter( ...
    gamma, ...
    topology, ...
    15, ...
    'k', ...
    'filled');

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Predictive Geometry-Regime Map');

% ---------------------------------
% Custom regime colormap
% ---------------------------------

cmap = [
0.2 0.4 0.9
0.9 0.5 0.1
0.9 0.8 0.2
0.5 0.1 0.7
];

colormap(cmap);

cb = colorbar;

cb.Ticks = [1 2 3 4];

cb.TickLabels = { ...
    'Asymptotic', ...
    'Curvature', ...
    'Topology', ...
    'Catastrophic'};

grid on;

% =====================================
% FIGURE 5
% CONFIDENCE VS INSTABILITY
% =====================================

figure;

% ---------------------------------
% Smooth instability field
% ---------------------------------

instability_smooth = ...
    imgaussfilt( ...
    O.instability_field,1.5);

surf( ...
    GG, ...
    TT, ...
    confidence_map, ...
    instability_smooth, ...
    'EdgeColor', 'none');

shading interp;

alpha(0.9);

xlabel('\gamma_{max}');

ylabel('Topology index');

zlabel('Prediction confidence');

title('Confidence-Instability Structure');

colormap(parula);

colorbar;

caxis([0 0.5]);

view(45,30);

grid on;

% =====================================
% FIGURE 6
% MASTER GEOMETRY-VALIDITY ATLAS
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    prediction_map);

axis xy;

hold on;

% =====================================
% THICK TRANSITION BOUNDARIES
% =====================================

contour( ...
    GG, TT, ...
    O.transition_corridor, ...
    [0.15 0.15], ...
    'k', ...
    'LineWidth', 2.5);

% =====================================
% SECONDARY TRANSITION STRUCTURE
% =====================================

contour( ...
    GG, TT, ...
    O.transition_corridor, ...
    [0.25 0.25], ...
    'Color', [0.15 0.15 0.15], ...
    'LineWidth', 1.2);

% =====================================
% SPARSE EMPIRICAL STATES
% =====================================

rng(1);

idx_sparse = randperm( ...
    length(gamma), ...
    round(0.35*length(gamma)));

scatter( ...
    gamma(idx_sparse), ...
    topology(idx_sparse), ...
    18, ...
    'k', ...
    'filled');

% =====================================
% MINIMAL REGION LABELS
% =====================================

text( ...
    0.14, 0.05, ...
    'Asymptotic Basin', ...
    'Color', 'w', ...
    'FontWeight', 'bold');

text( ...
    0.55, 0.05, ...
    'Curvature Corridor', ...
    'Color', 'k', ...
    'FontWeight', 'bold');

text( ...
    0.65, 0.30, ...
    'Topology Fragmentation', ...
    'Color', 'k', ...
    'FontWeight', 'bold');

text( ...
    1.10, 0.42, ...
    'Catastrophic Instability', ...
    'Color', 'w', ...
    'FontWeight', 'bold');

% =====================================
% CLEAN APPEARANCE
% =====================================

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Unified Geometry-Validity Atlas');

cmap = [
0.12 0.45 0.85
0.90 0.50 0.10
0.88 0.80 0.20
0.55 0.15 0.75
];

colormap(cmap);

cb = colorbar;

cb.Ticks = [1 2 3 4];

cb.TickLabels = { ...
    'Asymptotic', ...
    'Curvature', ...
    'Topology', ...
    'Catastrophic'};

grid on;

set(gca, ...
    'FontSize', 12, ...
    'LineWidth', 1.2);

box on;

% =====================================
% TRANSITION EVOLUTION FIGURE
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    O.transition_map);

axis xy;

hold on;

contour( ...
    GG, TT, ...
    O.transition_map, ...
    12, ...
    'k', ...
    'LineWidth', 1.2);

% =====================================
% EMPIRICAL TRANSITION TRAJECTORIES
% =====================================

[~, idx_sort] = sort(gamma);

plot( ...
    gamma(idx_sort), ...
    topology(idx_sort), ...
    'w-', ...
    'LineWidth', 2);

% =====================================
% DIRECTION ARROWS
% =====================================

idx_arrow = idx_sort(1:3:end);

xq = gamma(idx_arrow(1:end-1));

yq = topology(idx_arrow(1:end-1));

uq = diff(gamma(idx_arrow));

vq = diff(topology(idx_arrow));

quiver( ...
    xq, ...
    yq, ...
    uq, ...
    vq, ...
    0, ...
    'w', ...
    'LineWidth', 1.5);

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Geometry Transition Corridor Evolution');

colorbar;

grid on;

set(gca, ...
    'FontSize', 12, ...
    'LineWidth', 1.2);

% =====================================
% OCCUPANCY SPARSITY STRUCTURE
% =====================================

figure;

imagesc( ...
    O.gamma_grid, ...
    O.topology_grid, ...
    O.density_map);

axis xy;

hold on;

% =====================================
% DENSE REALIZABLE REGIONS
% =====================================

contour( ...
    GG, TT, ...
    double(O.dense_regions), ...
    [1 1], ...
    'w', ...
    'LineWidth', 2.5);

% =====================================
% SPARSE / UNSTABLE REGIONS
% =====================================

contour( ...
    GG, TT, ...
    double(O.instability_regions), ...
    [1 1], ...
    'r', ...
    'LineWidth', 2);

xlabel('\gamma_{max}');

ylabel('Topology index');

title('Geometry Occupancy Sparsity Structure');

colorbar;

grid on;

set(gca, ...
    'FontSize', 12, ...
    'LineWidth', 1.2);

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('PREDICTIVE VISUALIZATION COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated figures:\n');

fprintf('  1 - Soft regime probabilities\n');
fprintf('  2 - Predictive geometry score\n');
fprintf('  3 - Confidence field\n');
fprintf('  4 - Predictive regime map\n');
fprintf('  5 - Confidence-instability structure\n');
fprintf('  6 - Predictive validity landscape\n');

end