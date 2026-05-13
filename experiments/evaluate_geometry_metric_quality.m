function results = evaluate_geometry_metric_quality()
% EVALUATE_GEOMETRY_METRIC_QUALITY
%
% Block C:
% Composite metric evaluation
%
% Evaluates:
% - FORM error predictability
% - SORM error predictability
% - convergence behavior
% - feasibility relationships

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — METRIC QUALITY ANALYSIS\n');
fprintf('=====================================\n');

% =====================================
% LOAD METRICS
% =====================================

S = load( ...
    'results/final/composite_geometry_metrics.mat');

metrics = S.metrics;

% =====================================
% EXTRACT TARGETS
% =====================================

form_error = [metrics.form_error];

sorm_error = [metrics.sorm_error];

iterations = [metrics.iterations];

feasibility = [metrics.feasibility];

% =====================================
% METRIC NAMES
% =====================================

metric_names = { ...
    'Gamma1', ...
    'Gamma2', ...
    'Gamma3', ...
    'Gamma4', ...
    'Gamma5'};

results = struct();

% =====================================
% LOOP THROUGH METRICS
% =====================================

for k = 1:length(metric_names)

    metric_name = metric_names{k};

    fprintf('\n');
    fprintf('-------------------------------------\n');
    fprintf('%s\n', metric_name);
    fprintf('-------------------------------------\n');

    x = [metrics.(metric_name)];

    R = struct();

    % =================================
    % FORM ERROR
    % =================================

    [rho_form, p_form] = corr( ...
        x(:), ...
        form_error(:), ...
        'Rows', 'complete', ...
        'Type', 'Spearman');

    R.form_rho = rho_form;

    R.form_p = p_form;

    % =================================
    % SORM ERROR
    % =================================

    [rho_sorm, p_sorm] = corr( ...
        x(:), ...
        sorm_error(:), ...
        'Rows', 'complete', ...
        'Type', 'Spearman');

    R.sorm_rho = rho_sorm;

    R.sorm_p = p_sorm;

    % =================================
    % ITERATIONS
    % =================================

    [rho_iter, p_iter] = corr( ...
        x(:), ...
        iterations(:), ...
        'Rows', 'complete', ...
        'Type', 'Spearman');

    R.iter_rho = rho_iter;

    R.iter_p = p_iter;

    % =================================
    % FEASIBILITY
    % =================================

    [rho_feas, p_feas] = corr( ...
        x(:), ...
        feasibility(:), ...
        'Rows', 'complete', ...
        'Type', 'Spearman');

    R.feas_rho = rho_feas;

    R.feas_p = p_feas;

    % =================================
    % STORE
    % =================================

    results.(metric_name) = R;

    % =================================
    % PRINT
    % =================================

    fprintf('corr(metric, FORM error) : %.4f\n', ...
        rho_form);

    fprintf('corr(metric, SORM error) : %.4f\n', ...
        rho_sorm);

    fprintf('corr(metric, iterations) : %.4f\n', ...
        rho_iter);

    fprintf('corr(metric, feasibility): %.4f\n', ...
        rho_feas);

end

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/composite_metric_quality.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('METRIC QUALITY COMPLETE\n');
fprintf('=====================================\n');

end