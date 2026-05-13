function result = run_multipoint_form_hd(problem)

dim = problem.dimension;

% =====================================
% SEED GENERATION
% =====================================

centers = problem.branch_centers;

n_branches = size(centers,1);

seed_list = {};

% -------------------------------------
% branch-informed seeds
% -------------------------------------

for k = 1:n_branches

    c = centers(k,:)';

    seed_list{end+1} = 0.8 * c;

    seed_list{end+1} = 1.2 * c;

    seed_list{end+1} = ...
        c + 0.25 * randn(dim,1);

end

% -------------------------------------
% random exploratory seeds
% -------------------------------------

n_random = min(20, 2*dim);

for i = 1:n_random

    u0 = randn(dim,1);

    u0 = u0 / norm(u0);

    radius = 1 + 2*rand;

    seed_list{end+1} = radius * u0;

end

seeds = seed_list;

% =====================================
% RUN MULTIPLE FORMS
% =====================================

branch_results = struct([]);

for i = 1:length(seeds)

    problem_i = problem;

    problem_i.U0 = seeds{i};

    try

        res = run_form(problem_i);

        % ---------------------------------
        % SAFETY CHECKS
        % ---------------------------------

        if isempty(res)
            continue;
        end

        if ~isfield(res,'Pf')
            continue;
        end

        if isnan(res.Pf)
            continue;
        end

        if res.Pf <= 0
            continue;
        end

        % ---------------------------------
        % DESIGN POINT EXTRACTION
        % ---------------------------------

        U = [];

        if isfield(res,'U_star')

            U = res.U_star;

        elseif isfield(res,'u_star')

            U = res.u_star;

        elseif isfield(res,'u_mpp')

            U = res.u_mpp;

        elseif isfield(res,'design_point')

            U = res.design_point;

        end

        if isempty(U)
            continue;
        end

        res.U_mpp = U(:);

        branch_results = ...
            [branch_results; res];

    catch

    end

end

% =====================================
% EMPTY SAFETY
% =====================================

if isempty(branch_results)

    result = create_result_struct();

    result.method = 'MULTIPOINT_FORM_HD';

    result.Pf = 0;

    result.beta = Inf;

    result.design_points = [];

    result.weights = [];

    result.n_branches = 0;

    return;

end

% =====================================
% DUPLICATE FILTERING
% =====================================

tol_duplicate = 0.5;

unique_branches = struct([]);

for i = 1:length(branch_results)

    is_duplicate = false;

    for j = 1:length(unique_branches)

        d = norm( ...
            branch_results(i).U_mpp - ...
            unique_branches(j).U_mpp);

        if d < tol_duplicate

            is_duplicate = true;

            break;

        end

    end

    if ~is_duplicate

        unique_branches = ...
            [unique_branches; branch_results(i)];

    end

end

branch_results = unique_branches;

% =====================================
% AGGREGATE
% =====================================

n_final = length(branch_results);

Pf_total = 0;

weights = zeros(n_final,1);

DP = zeros(n_final, dim);

for i = 1:n_final

    Pf_i = branch_results(i).Pf;

    Pf_total = Pf_total + Pf_i;

    weights(i) = Pf_i;

    DP(i,:) = ...
        branch_results(i).U_mpp(:)';

end

% =====================================
% NORMALIZE WEIGHTS
% =====================================

if sum(weights) > 0

    weights = weights / sum(weights);

end

% =====================================
% BUILD RESULT
% =====================================

result = create_result_struct();

result.method = 'MULTIPOINT_FORM_HD';

result.branch_results = branch_results;

result.Pf = Pf_total;

result.beta = ...
    compute_beta_from_pf( ...
    max(Pf_total,1e-16));

result.design_points = DP;

result.weights = weights;

result.n_branches = n_final;

end