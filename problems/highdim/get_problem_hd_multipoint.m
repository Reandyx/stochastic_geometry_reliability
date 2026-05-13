function problem = get_problem_hd_multipoint(dim, params)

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
    params.beta_scale = 3.0;
end

if ~isfield(params,'fragmentation')
    params.fragmentation = 4.0;
end

if ~isfield(params,'branches')
    params.branches = max(4, round(dim/3));
end

if ~isfield(params,'softness')
    params.softness = 10;
end

% =====================================
% BASIC INFO
% =====================================

problem.name = sprintf( ...
    'HD Multipoint (n=%d)', dim);

problem.dimension = dim;

problem.mu = zeros(1,dim);

problem.sigma = ones(1,dim);

problem.dist = repmat({'normal'},1,dim);

problem.is_normal = true;

problem.is_independent = true;

problem.params = params;

% =====================================
% RANDOM SEED
% =====================================

rng(100 + dim);

% =====================================
% BRANCH CENTERS
% =====================================

centers = zeros(params.branches, dim);

for k = 1:params.branches

    v = randn(1,dim);

    v = v / norm(v);

    radius = ...
        params.fragmentation ...
        * (0.8 + 0.4*rand);

    centers(k,:) = radius * v;

end

problem.branch_centers = centers;

% =====================================
% BRANCH PARAMETERS
% =====================================

branch_thresholds = zeros(params.branches,1);

branch_curvature = zeros(params.branches,1);

branch_anisotropy = cell(params.branches,1);

for k = 1:params.branches

    branch_thresholds(k) = ...
        params.beta_scale ...
        + 0.3*randn;

    branch_curvature(k) = ...
        0.8 + 0.4*rand;

    % ---------------------------------
    % anisotropic geometry
    % ---------------------------------

    branch_anisotropy{k} = ...
        0.5 + rand(1,dim);

end

problem.branch_thresholds = ...
    branch_thresholds;

problem.branch_curvature = ...
    branch_curvature;

problem.branch_anisotropy = ...
    branch_anisotropy;

% =====================================
% LIMIT STATE
% =====================================

problem.gfun = @(X) ...
    hd_multipoint_gfun(X, problem);

problem.sample = @(N) ...
    sample_inputs(problem, N);

end

% =====================================
% LIMIT STATE FUNCTION
% =====================================

function g = hd_multipoint_gfun(X, problem)

params = problem.params;

centers = problem.branch_centers;

thresholds = ...
    problem.branch_thresholds;

curvatures = ...
    problem.branch_curvature;

anisotropy = ...
    problem.branch_anisotropy;

N = size(X,1);

nb = size(centers,1);

g_branches = zeros(N, nb);

for k = 1:nb

    C = centers(k,:);

    Xc = X - C;

    % ---------------------------------
    % anisotropic radial geometry
    % ---------------------------------

    w = anisotropy{k};

    r2 = sum(w .* Xc.^2,2);

    % ---------------------------------
    % nonlinear deformation
    % ---------------------------------

    nonlinear = ...
        0.25 * sum( ...
        sin(2*pi*Xc), 2);

    % ---------------------------------
    % local anisotropic distortion
    % ---------------------------------

    anisotropic = ...
        0.15 * sum( ...
        Xc(:,1:min(3,size(Xc,2))).^4, 2);

    % ---------------------------------
    % branch geometry
    % ---------------------------------

    gk = ...
        thresholds(k) ...
        - curvatures(k) * r2 ...
        + nonlinear ...
        - anisotropic;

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