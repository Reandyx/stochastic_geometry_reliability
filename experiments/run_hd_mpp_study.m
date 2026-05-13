function results = run_hd_mpp_study()

clc; 

fprintf('\n');
fprintf('=====================================\n');
fprintf('F3 — HD MPP MULTIPLICITY STUDY\n');
fprintf('=====================================\n');

rng(1);

dims = [2 4 8 16 32];

results = struct();

N_mcs = 5e4;

for i = 1:length(dims)

    dim = dims(i);

    fprintf('\n');
    fprintf('-------------------------------------\n');
    fprintf('DIMENSION = %d\n', dim);
    fprintf('-------------------------------------\n');

    % =====================================
    % PARAMETERS
    % =====================================

    params = struct();

    params.beta_scale    = 4.0;
    params.curvature     = 1.0;
    params.interaction   = 0.15;
    params.nonlinear     = 0.25;

    % stronger fragmentation
    params.fragmentation = 3.5;

    % branch proliferation
    params.branches      = max(3, round(dim/2));

    % =====================================
    % PROBLEM
    % =====================================

    problem = ...
        get_problem_hd_multipoint(dim, params);

    % =====================================
    % METHODS
    % =====================================

    res_form = run_form(problem);

    res_multi = run_multipoint_form_hd(problem);

    res_sorm = run_sorm(problem);

    res_mcs = run_mcs(problem, N_mcs);

    % =====================================
    % CAPTURE RATIOS
    % =====================================

    capture_single = ...
        res_form.Pf / res_mcs.Pf;

    capture_multi = min( ...
        res_multi.Pf / res_mcs.Pf, ...
        1.0);

    % =====================================
    % TOPOLOGY
    % =====================================

    topology = compute_topology_index( ...
        capture_single, ...
        capture_multi);

    % =====================================
    % MULTIPOINT METRICS
    % =====================================

    if isfield(res_multi, 'design_points')

        mpp_count = ...
            size(res_multi.design_points,1);

    else

        mpp_count = 1;

    end

    % =====================================
    % MPP SEPARATION
    % =====================================

    separation = NaN;

    if isfield(res_multi, 'design_points')

        DP = res_multi.design_points;

        if size(DP,1) >= 2

            D = pdist(DP);

            separation = mean(D);

        end

    end

    % =====================================
    % FORM ERROR
    % =====================================

    form_error = ...
        abs(res_form.Pf - res_mcs.Pf) ...
        / max(res_mcs.Pf,1e-12);

    % =====================================
    % MULTIPOINT ERROR
    % =====================================

    multi_error = ...
        abs(res_multi.Pf - res_mcs.Pf) ...
        / max(res_mcs.Pf,1e-12);

    % =====================================
    % MPP ENTROPY
    % =====================================

    if isfield(res_multi, 'weights')

        w = res_multi.weights(:);

        w = w / sum(w);

        mpp_entropy = ...
            -sum(w .* log(w + 1e-12));

    else

        mpp_entropy = NaN;

    end

    % =====================================
    % STORE
    % =====================================

    results(i).dim = dim;

    results(i).FORM = res_form;

    results(i).MULTI = res_multi;

    results(i).SORM = res_sorm;

    results(i).MCS = res_mcs;

    results(i).capture_single = ...
        capture_single;

    results(i).capture_multi = ...
        capture_multi;

    results(i).topology = topology;

    results(i).mpp_count = mpp_count;

    results(i).mpp_separation = separation;

    results(i).mpp_entropy = mpp_entropy;

    results(i).form_error = form_error;

    results(i).multi_error = multi_error;

    % =====================================
    % SUMMARY
    % =====================================

    fprintf('MPP count         = %d\n', ...
        mpp_count);

    fprintf('MPP separation    = %.4f\n', ...
        separation);

    fprintf('MPP entropy       = %.4f\n', ...
        mpp_entropy);

    fprintf('FORM capture      = %.4f\n', ...
        capture_single);

    fprintf('MULTI capture     = %.4f\n', ...
        capture_multi);

    fprintf('FORM error        = %.4f\n', ...
        form_error);

    fprintf('MULTI error       = %.4f\n', ...
        multi_error);

end

% =====================================
% SAVE
% =====================================

save( ...
    'results/blockF/high_dimensional/hd_mpp_study.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('HD MPP STUDY COMPLETE\n');
fprintf('=====================================\n');

fprintf('Saved:\n');
fprintf('results/blockF/high_dimensional/hd_mpp_study.mat\n');

end