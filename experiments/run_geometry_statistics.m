function results = run_geometry_statistics()
% RUN_GEOMETRY_STATISTICS
%
% Block C:
% Statistical validation framework
%
% Computes:
% - bootstrap confidence intervals
% - regression statistics
% - clustering structure
% - regime robustness
% - uncertainty estimates

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — STATISTICAL VALIDATION\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATABASE
% =====================================

S = load('results/final/geometryDB_v2.mat');

geometryDB = S.geometryDB;

N = length(geometryDB);

fprintf('Loaded states: %d\n', N);

% =====================================
% EXTRACT VARIABLES
% =====================================

gamma = [geometryDB.gamma_max]';

topology = [geometryDB.topology_index]';

form_error = [geometryDB.form_error]';

beta = [geometryDB.beta]';

condH = [geometryDB.cond_H]';

iterations = [geometryDB.iterations]';

regime_id = [geometryDB.regime_id]';

% =====================================
% CLEAN DATA
% =====================================

topology(isnan(topology)) = 0;

valid_idx = ...
    ~isnan(gamma) & ...
    ~isnan(form_error);

gamma_v = gamma(valid_idx);

topology_v = topology(valid_idx);

error_v = form_error(valid_idx);

% =====================================
% INITIALIZE
% =====================================

results = struct();

% =====================================
% BOOTSTRAP CORRELATION
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('BOOTSTRAP CORRELATIONS\n');
fprintf('-------------------------------------\n');

Nboot = 1000;

rho_boot = zeros(Nboot,1);

for b = 1:Nboot

    idx = randi(length(gamma_v), ...
        length(gamma_v), 1);

    rho_boot(b) = corr( ...
        gamma_v(idx), ...
        error_v(idx), ...
        'Type', 'Spearman', ...
        'Rows', 'complete');

end

CI = prctile(rho_boot, [2.5 97.5]);

results.bootstrap.gamma_error_mean = ...
    mean(rho_boot);

results.bootstrap.gamma_error_CI = CI;

fprintf('Bootstrap mean corr = %.4f\n', ...
    mean(rho_boot));

fprintf('95%% CI = [%.4f, %.4f]\n', ...
    CI(1), CI(2));

% =====================================
% LINEAR REGRESSION
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('REGRESSION ANALYSIS\n');
fprintf('-------------------------------------\n');

X = [ones(size(gamma_v)) ...
     gamma_v ...
     topology_v];

[b_reg,~,~,~,stats] = regress( ...
    error_v, X);

results.regression.coefficients = ...
    b_reg;

results.regression.R2 = ...
    stats(1);

results.regression.F = ...
    stats(2);

results.regression.p = ...
    stats(3);

fprintf('R^2 = %.4f\n', stats(1));

fprintf('Regression p = %.4f\n', stats(3));

% =====================================
% K-MEANS CLUSTERING
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('CLUSTERING ANALYSIS\n');
fprintf('-------------------------------------\n');

cluster_data = [ ...
    gamma_v ...
    topology_v ...
    error_v];

K = 3;

[idx_cluster, C] = kmeans( ...
    cluster_data, ...
    K, ...
    'Replicates', 10);

results.clustering.labels = ...
    idx_cluster;

results.clustering.centroids = ...
    C;

fprintf('Clusters identified: %d\n', K);

% =====================================
% REGIME ROBUSTNESS
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('REGIME ROBUSTNESS\n');
fprintf('-------------------------------------\n');

regime_names = { ...
    'Asymptotic', ...
    'Curvature', ...
    'Topology', ...
    'Catastrophic'};

for r = 1:4

    idx_r = regime_id == r;

    robustness.mean_error(r) = ...
        mean(form_error(idx_r), ...
        'omitnan');

    robustness.std_error(r) = ...
        std(form_error(idx_r), ...
        'omitnan');

    robustness.count(r) = ...
        sum(idx_r);

    fprintf('%s:\n', regime_names{r});

    fprintf('  Mean error = %.4f\n', ...
        robustness.mean_error(r));

    fprintf('  Std error  = %.4f\n', ...
        robustness.std_error(r));

    fprintf('  Count      = %d\n', ...
        robustness.count(r));

end

results.robustness = robustness;

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/geometry_statistics.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('STATISTICAL VALIDATION COMPLETE\n');
fprintf('=====================================\n');

end