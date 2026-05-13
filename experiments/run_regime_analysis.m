function results = run_regime_analysis()
% RUN_REGIME_ANALYSIS
%
% Block C:
% Regime-separated geometry analysis
%
% Computes:
% - regime statistics
% - conditional correlations
% - convergence behavior
% - geometry-validity summaries

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — REGIME ANALYSIS\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATABASE
% =====================================

S = load('results/final/geometryDB_v2.mat');

geometryDB = S.geometryDB;

N = length(geometryDB);

fprintf('Loaded states: %d\n', N);

% =====================================
% REGIME DEFINITIONS
% =====================================

regime_names = { ...
    'asymptotically_valid', ...
    'curvature_dominated', ...
    'topology_dominated', ...
    'catastrophic_breakdown'};

results = struct();

% =====================================
% LOOP THROUGH REGIMES
% =====================================

for r = 1:length(regime_names)

    regime_name = regime_names{r};

    fprintf('\n');
    fprintf('-------------------------------------\n');
    fprintf('REGIME: %s\n', regime_name);
    fprintf('-------------------------------------\n');

    % =================================
    % FILTER REGIME
    % =================================

    idx = strcmp( ...
        {geometryDB.regime_name}, ...
        regime_name);

    subset = geometryDB(idx);

    n_regime = length(subset);

    fprintf('Samples: %d\n', n_regime);

    if n_regime == 0
        continue;
    end

    % =================================
    % EXTRACT VARIABLES
    % =================================

    gamma = [subset.gamma_max];

    topology = [subset.topology_index];

    form_error = [subset.form_error];

    sorm_error = [subset.sorm_error];

    condH = [subset.cond_H];

    iterations = [subset.iterations];

    beta = [subset.beta];

    convergence = [subset.converged];

    capture_ratio = [subset.capture_ratio];

    % =================================
    % SUMMARY STATS
    % =================================

    R = struct();

    R.name = regime_name;

    R.N = n_regime;

    R.mean_gamma = mean(gamma, 'omitnan');

    R.mean_topology = ...
        mean(topology, 'omitnan');

    R.mean_form_error = ...
        mean(form_error, 'omitnan');

    R.mean_sorm_error = ...
        mean(sorm_error, 'omitnan');

    R.mean_condH = ...
        mean(condH, 'omitnan');

    R.mean_iterations = ...
        mean(iterations, 'omitnan');

    R.mean_beta = ...
        mean(beta, 'omitnan');

    R.mean_capture = ...
        mean(capture_ratio, 'omitnan');

    R.convergence_rate = ...
        mean(convergence);

    % =================================
    % CONDITIONAL CORRELATIONS
    % =================================

    if length(gamma) >= 3

        [rho_gamma, p_gamma] = corr( ...
            gamma(:), ...
            form_error(:), ...
            'Rows', 'complete', ...
            'Type', 'Spearman');

    else

        rho_gamma = NaN;
        p_gamma = NaN;

    end

    if length(topology) >= 3

        [rho_topology, p_topology] = corr( ...
            topology(:), ...
            form_error(:), ...
            'Rows', 'complete', ...
            'Type', 'Spearman');

    else

        rho_topology = NaN;
        p_topology = NaN;

    end

    R.corr_gamma_error = rho_gamma;

    R.p_gamma_error = p_gamma;

    R.corr_topology_error = ...
        rho_topology;

    R.p_topology_error = ...
        p_topology;

    % =================================
    % STORE
    % =================================

    results.(regime_name) = R;

    % =================================
    % PRINT SUMMARY
    % =================================

    fprintf('Mean FORM error      : %.4f\n', ...
        R.mean_form_error);

    fprintf('Mean topology index  : %.4f\n', ...
        R.mean_topology);

    fprintf('Mean gamma           : %.4f\n', ...
        R.mean_gamma);

    fprintf('Convergence rate     : %.4f\n', ...
        R.convergence_rate);

    fprintf('corr(gamma,error)    : %.4f\n', ...
        R.corr_gamma_error);

    fprintf('corr(topology,error) : %.4f\n', ...
        R.corr_topology_error);

end

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/regime_analysis.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('REGIME ANALYSIS COMPLETE\n');
fprintf('=====================================\n');

end