function problem = get_problem_hd_rare_calibrated( ...
    dim, ...
    beta_target, ...
    params)

% =====================================
% DEFAULTS
% =====================================

if nargin < 3
    params = struct();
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
    params.fragmentation = 3.0;
end

if ~isfield(params,'branches')
    params.branches = max(3, round(dim/2));
end

if ~isfield(params,'softness')
    params.softness = 12;
end

% =====================================
% BASIC INFO
% =====================================

problem = struct();

problem.name = sprintf( ...
    'HD Rare Calibrated d=%d beta=%.1f', ...
    dim, beta_target);

problem.dimension = dim;

problem.mu = zeros(1,dim);

problem.sigma = ones(1,dim);

problem.dist = repmat({'normal'},1,dim);

problem.is_normal = true;

problem.is_independent = true;

% =====================================
% PARAMETERS
% =====================================

problem.beta_target = beta_target;

problem.curvature = ...
    params.curvature;

problem.interaction = ...
    params.interaction;

problem.nonlinear = ...
    params.nonlinear;

problem.fragmentation = ...
    params.fragmentation;

problem.branches = ...
    params.branches;

problem.softness = ...
    params.softness;

% =====================================
% BRANCH CENTERS
% =====================================

rng(100 + dim + round(10*beta_target));

centers = zeros(problem.branches, dim);

for k = 1:problem.branches

    v = randn(1,dim);

    v = v / norm(v);

    radius = ...
        beta_target ...
        * (0.9 + 0.2*rand);

    centers(k,:) = radius * v;

end

problem.branch_centers = centers;

% =====================================
% LOCAL CURVATURES
% =====================================

local_curvature = zeros(problem.branches,1);

for k = 1:problem.branches

    local_curvature(k) = ...
        0.8 + 0.4*rand;

end

problem.local_curvature = ...
    local_curvature;

% =====================================
% LIMIT STATE
% =====================================

problem.gfun = @(X) ...
    hd_rare_gfun(X, problem);

problem.sample = @(N) ...
    sample_inputs(problem, N);

end

% =====================================
% LIMIT STATE FUNCTION
% =====================================

function g = hd_rare_gfun(X,problem)

N = size(X,1);

d = problem.dimension;

frag = problem.fragmentation;

nb = problem.branches;

ksoft = problem.softness;

centers = problem.branch_centers;

curvatures = ...
    problem.local_curvature;

g_all = zeros(N,nb);

for k = 1:nb

    C = centers(k,:);

    Xc = X - C;

    r = sqrt(sum(Xc.^2,2));

    nonlinear = ...
        0.25 * sum( ...
        sin(frag * Xc), 2);

    anisotropic = ...
        0.15 * sum( ...
        Xc(:,1:min(3,d)).^4, 2);

    gk = ...
        curvatures(k) ...
        - r ...
        + nonlinear ...
        - anisotropic;

    g_all(:,k) = gk;

end

% =====================================
% SOFT MINIMUM
% =====================================

m = min(g_all,[],2);

g = m ...
    - (1/ksoft) * log( ...
    sum(exp(-ksoft * (g_all - m)),2));

end