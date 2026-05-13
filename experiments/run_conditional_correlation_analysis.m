function results = run_conditional_correlation_analysis()
% RUN_CONDITIONAL_CORRELATION_ANALYSIS
%
% Block C:
% Conditional geometry-validity correlations
%
% Computes:
% - conditional curvature validity
% - topology-conditioned behavior
% - conditioning relationships
% - rare-event feasibility correlations

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — CONDITIONAL CORRELATIONS\n');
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

gamma = [geometryDB.gamma_max];

topology = [geometryDB.topology_index];

form_error = [geometryDB.form_error];

sorm_error = [geometryDB.sorm_error];

condH = [geometryDB.cond_H];

iterations = [geometryDB.iterations];

beta = [geometryDB.beta];

feasibility = [geometryDB.feasibility_index];

converged = [geometryDB.converged];

% =====================================
% CONDITIONS
% =====================================

idx_connected = topology < 0.10;

idx_fragmented = topology >= 0.10;

idx_high_gamma = gamma >= 0.50;

idx_low_gamma = gamma < 0.50;

idx_converged = converged == 1;

idx_catastrophic = ...
    strcmp( ...
    {geometryDB.regime_name}, ...
    'catastrophic_breakdown');

% =====================================
% INITIALIZE
% =====================================

results = struct();

% =====================================
% CONDITIONAL CURVATURE VALIDITY
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('CONNECTED TOPOLOGY\n');
fprintf('-------------------------------------\n');

[rho1, p1] = corr( ...
    gamma(idx_connected)', ...
    form_error(idx_connected)', ...
    'Rows', 'complete', ...
    'Type', 'Spearman');

results.connected.gamma_error_rho = rho1;
results.connected.gamma_error_p = p1;

fprintf('corr(gamma,error | connected) = %.4f\n', rho1);
fprintf('p-value                       = %.4f\n', p1);

% =====================================
% FRAGMENTED TOPOLOGY
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('FRAGMENTED TOPOLOGY\n');
fprintf('-------------------------------------\n');

[rho2, p2] = corr( ...
    gamma(idx_fragmented)', ...
    form_error(idx_fragmented)', ...
    'Rows', 'complete', ...
    'Type', 'Spearman');

results.fragmented.gamma_error_rho = rho2;
results.fragmented.gamma_error_p = p2;

fprintf('corr(gamma,error | fragmented) = %.4f\n', rho2);
fprintf('p-value                        = %.4f\n', p2);

% =====================================
% TOPOLOGY EFFECT
% =====================================

[rho3, p3] = corr( ...
    topology(idx_fragmented)', ...
    form_error(idx_fragmented)', ...
    'Rows', 'complete', ...
    'Type', 'Spearman');

results.fragmented.topology_error_rho = rho3;
results.fragmented.topology_error_p = p3;

fprintf('\n');
fprintf('corr(topology,error | fragmented) = %.4f\n', rho3);
fprintf('p-value                           = %.4f\n', p3);

% =====================================
% CONDITIONING VS ITERATIONS
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('CONDITIONING ANALYSIS\n');
fprintf('-------------------------------------\n');

[rho4, p4] = corr( ...
    condH(idx_converged)', ...
    iterations(idx_converged)', ...
    'Rows', 'complete', ...
    'Type', 'Spearman');

results.conditioning.cond_iterations_rho = rho4;
results.conditioning.cond_iterations_p = p4;

fprintf('corr(condH,iterations | converged) = %.4f\n', rho4);
fprintf('p-value                            = %.4f\n', p4);

% =====================================
% RARE-EVENT FEASIBILITY
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('RARE EVENT FEASIBILITY\n');
fprintf('-------------------------------------\n');

[rho5, p5] = corr( ...
    beta(:), ...
    feasibility(:), ...
    'Rows', 'complete', ...
    'Type', 'Spearman');

results.rare.beta_feasibility_rho = rho5;
results.rare.beta_feasibility_p = p5;

fprintf('corr(beta,feasibility) = %.4f\n', rho5);
fprintf('p-value                = %.4f\n', p5);

% =====================================
% HIGH GAMMA REGIME
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('HIGH GAMMA ONLY\n');
fprintf('-------------------------------------\n');

[rho6, p6] = corr( ...
    gamma(idx_high_gamma)', ...
    form_error(idx_high_gamma)', ...
    'Rows', 'complete', ...
    'Type', 'Spearman');

results.high_gamma.gamma_error_rho = rho6;
results.high_gamma.gamma_error_p = p6;

fprintf('corr(gamma,error | high gamma) = %.4f\n', rho6);
fprintf('p-value                        = %.4f\n', p6);

% =====================================
% LOW GAMMA REGIME
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('LOW GAMMA ONLY\n');
fprintf('-------------------------------------\n');

[rho7, p7] = corr( ...
    gamma(idx_low_gamma)', ...
    form_error(idx_low_gamma)', ...
    'Rows', 'complete', ...
    'Type', 'Spearman');

results.low_gamma.gamma_error_rho = rho7;
results.low_gamma.gamma_error_p = p7;

fprintf('corr(gamma,error | low gamma) = %.4f\n', rho7);
fprintf('p-value                       = %.4f\n', p7);

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/conditional_correlations.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('CONDITIONAL ANALYSIS COMPLETE\n');
fprintf('=====================================\n');

end