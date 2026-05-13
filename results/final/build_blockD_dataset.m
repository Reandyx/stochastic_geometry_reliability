function geometryDB = build_blockD_dataset()
% BUILD_BLOCKD_DATASET
%
% Block D:
% Unified geometry-state database construction
%
% Purpose:
% - flatten all geometry studies
% - unify geometry-state representation
% - construct predictive phase-space dataset
% - prepare occupancy / transition analysis
%
% Output:
% results/final/blockD_geometryDB.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK D — GEOMETRY DATABASE\n');
fprintf('=====================================\n');

geometryDB = [];

% =====================================
% STUDY FILES
% =====================================

study_files = { ...
    'results/curvature/raw/data.mat', ...
    'results/topology/raw/data.mat', ...
    'results/conditioning/raw/data.mat', ...
    'results/rare_event/raw/data.mat', ...
    'results/multipoint/raw/data.mat', ...
    'results/phase_space/raw/data.mat'};

study_names = { ...
    'curvature', ...
    'topology', ...
    'conditioning', ...
    'rare_event', ...
    'multipoint', ...
    'phase_space'};

% =====================================
% INITIALIZE
% =====================================

row_id = 1;

% =====================================
% LOOP THROUGH STUDIES
% =====================================

for s = 1:length(study_files)

    file = study_files{s};

    fprintf('\n');
    fprintf('-------------------------------------\n');
    fprintf('Loading study: %s\n', ...
        study_names{s});
    fprintf('-------------------------------------\n');

    if ~exist(file, 'file')

        warning(['Missing file: ', file]);
        continue;

    end

    S = load(file);

    % ---------------------------------
    % Detect variable
    % ---------------------------------

    if isfield(S, 'results')

        data = S.results;

    elseif isfield(S, 'dataset_new')

        data = S.dataset_new;

    else

        warning('Unknown data structure');
        continue;

    end

    % =================================
    % LOOP THROUGH STATES
    % =================================

    for i = 1:length(data)

        % ---------------------------------
        % Geometry existence
        % ---------------------------------

        if ~isfield(data(i), 'geometry')

            warning('Missing geometry descriptor');
            continue;

        end

        G = data(i).geometry;

        row = struct();

        % =================================
        % IDENTIFIERS
        % =================================

        row.row_id = row_id;

        row.study = study_names{s};

        if isfield(data(i), 'study')
            row.study_subtype = data(i).study;
        else
            row.study_subtype = '';
        end

        % =================================
        % GEOMETRY METRICS
        % =================================

        row.gamma_max  = safe_field(G, 'gamma_max');
        row.gamma_rms  = safe_field(G, 'gamma_rms');
        row.gamma_mean = safe_field(G, 'gamma_mean');
        row.gamma_std  = safe_field(G, 'gamma_std');

        row.anisotropy = safe_field(G, 'anisotropy');

        % =================================
        % TOPOLOGY
        % =================================

        row.topology_index = ...
            safe_field(G, 'topology_index');

        row.capture_ratio = ...
            safe_field(G, 'capture_ratio');

        row.capture_single = ...
            safe_field(G, 'capture_single');

        row.capture_multi = ...
            safe_field(G, 'capture_multi');

        % =================================
        % RELIABILITY
        % =================================

        row.beta = safe_field(G, 'beta');

        row.Pf_FORM = safe_field(G, 'Pf_FORM');

        row.Pf_SORM = safe_field(G, 'Pf_SORM');

        row.Pf_MCS = safe_field(G, 'Pf_MCS');

        % =================================
        % VALIDITY ERRORS
        % =================================

        row.form_error = ...
            safe_field(G, 'form_error');

        row.sorm_error = ...
            safe_field(G, 'sorm_error');

        % ---------------------------------
        % SORM improvement ratio
        % ---------------------------------

        eps_val = 1e-12;

        if ~isnan(row.sorm_error) && ...
           row.sorm_error > 0

            row.sorm_improvement = ...
                row.form_error / ...
                (row.sorm_error + eps_val);

        else

            row.sorm_improvement = NaN;

        end

        % =================================
        % CONDITIONING
        % =================================

        row.cond_H = safe_field(G, 'cond_H');

        row.iterations = ...
            safe_field(G, 'iterations');

        row.residual = ...
            safe_field(G, 'residual');

        row.converged = ...
            safe_field(G, 'converged');

        % =================================
        % FEASIBILITY
        % =================================

        % ---------------------------------
        % Simple interpretable metric
        % ---------------------------------

        iter_term = safe_log(row.iterations);

        cond_term = safe_log(row.cond_H);

        error_term = safe_log(row.form_error);

        row.feasibility_index = ...
            iter_term + ...
            0.5 * cond_term + ...
            error_term;

        % =================================
        % REGIME CLASSIFICATION
        % =================================

        regime = classify_geometry_regime(G);

        row.regime_id = regime.id;

        row.regime_name = regime.name;

        % =================================
        % TRANSITION SCORE
        % =================================

        gamma_n = normalize_safe(row.gamma_max);

        topology_n = normalize_safe( ...
            row.topology_index);

        error_n = normalize_safe( ...
            row.form_error);

        cond_n = normalize_safe(log10( ...
            row.cond_H + 1));

        row.transition_score = ...
            0.30 * gamma_n + ...
            0.30 * topology_n + ...
            0.25 * error_n + ...
            0.15 * cond_n;

        % =================================
        % CATASTROPHIC FLAG
        % =================================

        row.is_catastrophic = ...
            row.regime_id == 4;

        % =================================
        % APPEND
        % =================================

        geometryDB = [geometryDB; row];

        row_id = row_id + 1;

    end

end

% =====================================
% CLEAN DATABASE
% =====================================

fprintf('\n');
fprintf('Cleaning database...\n');

geometryDB = fill_missing_topology(geometryDB);

% =====================================
% SAVE
% =====================================

if ~exist('results/final', 'dir')
    mkdir('results/final');
end

save( ...
    'results/final/blockD_geometryDB.mat', ...
    'geometryDB');

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK D DATABASE COMPLETE\n');
fprintf('=====================================\n');

fprintf('Total geometry states: %d\n', ...
    length(geometryDB));

fprintf('\n');

fprintf('Regime distribution:\n');

for r = 1:4

    n_r = sum([geometryDB.regime_id] == r);

    fprintf('  Regime %d : %d\n', r, n_r);

end

fprintf('\n');
fprintf('Saved:\n');
fprintf('results/final/blockD_geometryDB.mat\n');

end

% =====================================
% HELPER FUNCTIONS
% =====================================

function value = safe_field(S, fieldname)

if isfield(S, fieldname)

    value = S.(fieldname);

    if isempty(value)
        value = NaN;
    end

else

    value = NaN;

end

end

% =====================================

function y = safe_log(x)

if isnan(x) || x <= 0

    y = 0;

else

    y = log(1 + x);

end

end

% =====================================

function y = normalize_safe(x)

if isnan(x)

    y = 0;

else

    y = x / (1 + abs(x));

end

end

% =====================================

function DB = fill_missing_topology(DB)

for k = 1:length(DB)

    if isnan(DB(k).topology_index)

        DB(k).topology_index = 0;

    end

    if isnan(DB(k).capture_ratio)

        DB(k).capture_ratio = 1;

    end

end

end