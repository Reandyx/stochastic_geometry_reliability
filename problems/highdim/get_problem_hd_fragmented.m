function problem = get_problem_hd_fragmented(dim, params)

if nargin < 1
    dim = 8;
end

if nargin < 2
    params = struct();
end

% =====================================
% DEFAULT PARAMETERS
% =====================================

if ~isfield(params,'beta_scale')
    params.beta_scale = 4.0;
end

if ~isfield(params,'curvature')
    params.curvature = 1.0;
end

if ~isfield(params,'interaction')
    params.interaction = 0.15;
end

if ~isfield(params,'nonlinear')
    params.nonlinear = 0.25;
end

if ~isfield(params,'fragmentation')
    params.fragmentation = 2.0;
end

if ~isfield(params,'branches')
    params.branches = 2;
end

if ~isfield(params,'softness')
    params.softness = 12;
end

if ~isfield(params,'frequency')
    params.frequency = 2*pi;
end

% =====================================
% BASIC PROBLEM INFO
% =====================================

problem.name = sprintf( ...
    'HD Fragmented (n=%d)', dim);

problem.dimension = dim;

problem.mu = zeros(1,dim);

problem.sigma = ones(1,dim);

problem.dist = repmat({'normal'},1,dim);

problem.is_normal = true;

problem.is_independent = true;

% =====================================
% STORE PARAMETERS
% =====================================

problem.params = params;

% =====================================
% RANDOM COUPLING MATRIX
% =====================================

rng(10 + dim);

A = randn(dim);

A = 0.5 * (A + A');

A = A / norm(A,'fro');

problem.coupling_matrix = A;

% =====================================
% BRANCH CENTERS
% =====================================

centers = zeros(params.branches, dim);

for k = 1:params.branches

    v = randn(1,dim);

    v = v / norm(v);

    centers(k,:) = ...
        params.fragmentation * v;

end

problem.branch_centers = centers;

% =====================================
% LIMIT STATE
% =====================================

problem.gfun = @(X) ...
    hd_fragmented_gfun(X, problem);

problem.sample = @(N) ...
    sample_inputs(problem, N);

end

% =====================================
% LIMIT STATE FUNCTION
% =====================================

function g = hd_fragmented_gfun(X, problem)

params = problem.params;

A = problem.coupling_matrix;

centers = problem.branch_centers;

N = size(X,1);

nb = size(centers,1);

g_branches = zeros(N, nb);

for k = 1:nb

    C = centers(k,:);

    Xc = X - C;

    % ---------------------------------
    % quadratic geometry
    % ---------------------------------

    quad_term = ...
        sum(Xc.^2, 2);

    % ---------------------------------
    % interaction coupling
    % ---------------------------------

    interact_term = zeros(N,1);

    for i = 1:N

        interact_term(i) = ...
            Xc(i,:) * A * Xc(i,:)';

    end

    % ---------------------------------
    % nonlinear deformation
    % ---------------------------------

    nonlinear_term = ...
        sum( ...
        sin(params.frequency * Xc), ...
        2);

    % ---------------------------------
    % branch geometry
    % ---------------------------------

    threshold = ...
        params.beta_scale * (problem.dimension^(2/3));
    
    gk = ...
        threshold ...
        - params.curvature * quad_term ...
        + params.interaction * interact_term ...
        + params.nonlinear * nonlinear_term;

    g_branches(:,k) = gk;

end

% =====================================
% SOFT MINIMUM
% =====================================

ksoft = params.softness;

m = min(g_branches, [], 2);

g = m ...
    - (1/ksoft) * log( ...
    sum(exp(-ksoft * (g_branches - m)),2));

end