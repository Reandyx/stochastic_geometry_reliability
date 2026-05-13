function geometryDB = build_geometry_master_v2()
% BUILD_GEOMETRY_MASTER_V2
%
% Block C:
% Unified geometry-validity database
%
% Extends:
% - geometry_master_dataset
%
% Adds:
% - validity regimes
% - derived metrics
% - regime scores
% - geometry flags
%
% Produces:
% results/final/geometryDB_v2.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — BUILD GEOMETRY DB V2\n');
fprintf('=====================================\n');

% =====================================
% LOAD MASTER DATASET
% =====================================

S = load('results/final/geometry_master_dataset.mat');

geometry_master = S.geometry_master;

N = length(geometry_master);

fprintf('Loaded geometry states: %d\n', N);

% =====================================
% INITIALIZE OUTPUT
% =====================================

geometryDB = geometry_master;

% =====================================
% LOOP THROUGH STATES
% =====================================

for i = 1:N

    G = geometry_master(i);

    % =================================
    % SAFETY / DEFAULTS
    % =================================

    if ~isfield(G, 'gamma_max') || isempty(G.gamma_max)
        G.gamma_max = NaN;
    end

    if ~isfield(G, 'topology_index') || isempty(G.topology_index)
        G.topology_index = NaN;
    end

    if ~isfield(G, 'cond_H') || isempty(G.cond_H)
        G.cond_H = NaN;
    end

    if ~isfield(G, 'beta') || isempty(G.beta)
        G.beta = NaN;
    end

    if ~isfield(G, 'form_error') || isempty(G.form_error)
        G.form_error = NaN;
    end

    if ~isfield(G, 'converged') || isempty(G.converged)
        G.converged = false;
    end

    % =================================
    % TOPOLOGY CLEANUP
    % =================================

    T = G.topology_index;

    if isnan(T)
        T = 0;
    end

    geometryDB(i).topology_index = T;

    % =================================
    % CONNECTIVITY FLAGS
    % =================================

    geometryDB(i).connected_flag = ...
        T < 0.10;

    geometryDB(i).fragmented_flag = ...
        T >= 0.10;

    % =================================
    % CATASTROPHIC FLAG
    % =================================

    catastrophic = false;

    if ~G.converged
        catastrophic = true;
    end

    if ~isnan(G.form_error)

        if G.form_error > 1.0
            catastrophic = true;
        end

    end

    geometryDB(i).catastrophic_flag = catastrophic;

    % =================================
    % RARE EVENT FLAG
    % =================================

    rare_flag = false;

    if ~isnan(G.beta)

        if G.beta >= 4
            rare_flag = true;
        end

    end

    geometryDB(i).rare_event_flag = rare_flag;

    % =================================
    % FEASIBILITY INDEX
    % =================================

    if isnan(G.beta)

        feasibility_index = NaN;

    else

        feasibility_index = ...
            G.beta * (1 + T);

    end

    geometryDB(i).feasibility_index = ...
        feasibility_index;

    % =================================
    % COMPOSITE GEOMETRY METRIC
    % =================================

    gamma = G.gamma_max;

    condH = G.cond_H;

    if isnan(condH) || condH <= 0
        cond_term = 0;
    else
        cond_term = log10(condH);
    end

    composite_metric = ...
        gamma + T + cond_term;

    geometryDB(i).geometry_composite = ...
        composite_metric;

    % =================================
    % REGIME SCORES
    % =================================

    score_curvature = gamma;

    score_topology = T;

    if isnan(G.form_error)
        score_catastrophic = 1;
    else
        score_catastrophic = ...
            double(catastrophic) ...
            + G.form_error;
    end

    geometryDB(i).score_curvature = ...
        score_curvature;

    geometryDB(i).score_topology = ...
        score_topology;

    geometryDB(i).score_catastrophic = ...
        score_catastrophic;

    % =================================
    % REGIME CLASSIFICATION
    % =================================

    regime = classify_geometry_regime(G);

    geometryDB(i).regime_id = ...
        regime.id;

    geometryDB(i).regime_name = ...
        regime.name;

end

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/geometryDB_v2.mat', ...
    'geometryDB');

fprintf('\n');
fprintf('=====================================\n');
fprintf('GEOMETRY DB V2 COMPLETE\n');
fprintf('=====================================\n');

fprintf('Total states: %d\n', N);

end