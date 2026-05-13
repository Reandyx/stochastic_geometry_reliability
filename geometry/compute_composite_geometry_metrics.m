function metrics = compute_composite_geometry_metrics()
% COMPUTE_COMPOSITE_GEOMETRY_METRICS
%
% Block C:
% Composite geometry descriptor construction
%
% Constructs exploratory multi-scale
% geometry-validity metrics

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — COMPOSITE GEOMETRY METRICS\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATABASE
% =====================================

S = load('results/final/geometryDB_v2.mat');

geometryDB = S.geometryDB;

N = length(geometryDB);

fprintf('Loaded states: %d\n', N);

% =====================================
% INITIALIZE
% =====================================

metrics = struct();

% =====================================
% LOOP THROUGH STATES
% =====================================

for i = 1:N

    G = geometryDB(i);

    gamma = G.gamma_max;

    T = G.topology_index;

    beta = G.beta;

    condH = G.cond_H;

    % =================================
    % SAFETY
    % =================================

    if isnan(gamma)
        gamma = 0;
    end

    if isnan(T)
        T = 0;
    end

    if isnan(beta)
        beta = 0;
    end

    if isnan(condH) || condH <= 0
        cond_term = 0;
    else
        cond_term = log10(condH);
    end

    % =================================
    % METRIC FAMILY 1
    % Additive local + topology
    % =================================

    metrics(i).Gamma1 = ...
        gamma + T;

    % =================================
    % METRIC FAMILY 2
    % Add conditioning
    % =================================

    metrics(i).Gamma2 = ...
        gamma + T + cond_term;

    % =================================
    % METRIC FAMILY 3
    % Multiplicative interaction
    % =================================

    metrics(i).Gamma3 = ...
        gamma * (1 + T);

    % =================================
    % METRIC FAMILY 4
    % Feasibility geometry
    % =================================

    metrics(i).Gamma4 = ...
        beta * (1 + T);

    % =================================
    % METRIC FAMILY 5
    % Full exploratory composite
    % =================================

    metrics(i).Gamma5 = ...
        gamma + T + cond_term ...
        + beta / 10;

    % =================================
    % STORE TARGETS
    % =================================

    metrics(i).form_error = ...
        G.form_error;

    metrics(i).sorm_error = ...
        G.sorm_error;

    metrics(i).iterations = ...
        G.iterations;

    metrics(i).feasibility = ...
        G.feasibility_index;

    metrics(i).regime_name = ...
        G.regime_name;

end

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/composite_geometry_metrics.mat', ...
    'metrics');

fprintf('\n');
fprintf('Composite metrics computed.\n');

end