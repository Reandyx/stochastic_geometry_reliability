function study = run_hd_geometry_study()
% RUN_HD_GEOMETRY_STUDY
%
% BLOCK F:
% High-dimensional geometry degradation study
%
% Produces:
% results/blockF/high_dimensional/hd_geometry_study.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK F — HD GEOMETRY STUDY\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% CONFIGURATION
% =====================================

dims = [2 4 6 8 12 16 24 32];

N_mcs = 2e4;

study = struct();

% =====================================
% LOOP
% =====================================

for i = 1:length(dims)

    dim = dims(i);

    fprintf('\n');
    fprintf('-------------------------------------\n');
    fprintf('DIMENSION = %d\n', dim);
    fprintf('-------------------------------------\n');

    % =================================
    % PARAMETERS
    % =================================

    params = struct();

    params.beta_scale    = 5.0;
    params.curvature     = 1.0;
    
    params.interaction   = 0.05;
    params.nonlinear     = 0.08;
    
    params.fragmentation = 0.8;
    
    params.branches      = 2;

    % =================================
    % PROBLEM
    % =================================

    problem = ...
        get_problem_hd_fragmented(dim, params);

    % =================================
    % METHODS
    % =================================

    res_form = run_form(problem);

    try
        res_sorm = run_sorm(problem);
    catch
        res_sorm = struct();
        res_sorm.kappa = NaN;
        res_sorm.Pf = NaN;
    end

    res_mcs = run_mcs(problem, N_mcs);

    % =================================
    % GEOMETRY
    % =================================

    G = build_geometry_descriptor( ...
        res_form, ...
        res_sorm, ...
        res_mcs);

    % =================================
    % FAILURE DISPERSION
    % =================================

    X = sample_inputs(problem, N_mcs);

    g = evaluate_limit_state(problem, X);

    Xf = X(g <= 0,:);

    if size(Xf,1) > 5

        C = cov(Xf);

        failure_dispersion = trace(C);

    else

        failure_dispersion = NaN;

    end

    % =================================
    % FAILURE ENTROPY
    % =================================
    
    failure_entropy = ...
        compute_failure_entropy(Xf);

    % =================================
    % STORE
    % =================================

    study(i).dim = dim;

    study(i).FORM = res_form;

    study(i).SORM = res_sorm;

    study(i).MCS = res_mcs;

    study(i).geometry = G;

    study(i).Pf_FORM = res_form.Pf;

    study(i).Pf_MCS = res_mcs.Pf;

    study(i).form_error = G.form_error;

    study(i).cond_H = G.cond_H;

    study(i).iterations = G.iterations;

    study(i).converged = G.converged;

    study(i).gamma_max = G.gamma_max;

    study(i).topology_index = G.topology_index;

    study(i).geometry_class = G.geometry_class;

    study(i).failure_dispersion = ...
        failure_dispersion;

    study(i).failure_entropy = ...
        failure_entropy;

    % =================================
    % PRINT
    % =================================

    fprintf('Pf_FORM            = %.4e\n', ...
        res_form.Pf);

    fprintf('Pf_MCS             = %.4e\n', ...
        res_mcs.Pf);

    fprintf('FORM error         = %.4f\n', ...
        G.form_error);

    fprintf('cond(H)            = %.4e\n', ...
        G.cond_H);

    fprintf('iterations         = %d\n', ...
        G.iterations);

    fprintf('converged          = %d\n', ...
        G.converged);

    fprintf('failure dispersion = %.4f\n', ...
        failure_dispersion);

    fprintf('failure entropy    = %.4f\n', ...
        failure_entropy);

end

% =====================================
% SAVE
% =====================================

save_dir = ...
    'results/blockF/high_dimensional';

if ~exist(save_dir, 'dir')
    mkdir(save_dir);
end

save( ...
    fullfile( ...
        save_dir, ...
        'hd_geometry_study.mat'), ...
    'study');

fprintf('\n');
fprintf('=====================================\n');
fprintf('HD GEOMETRY STUDY COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved:\n');
fprintf('%s\n', ...
    fullfile( ...
        save_dir, ...
        'hd_geometry_study.mat'));

end