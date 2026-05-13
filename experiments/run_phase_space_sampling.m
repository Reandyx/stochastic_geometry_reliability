function dataset_new = run_phase_space_sampling()
% RUN_PHASE_SPACE_SAMPLING
%
% Block B:
% Systematic geometry manifold exploration
%
% Sweeps:
% - curvature
% - topology
% - rare-event scale
%
% Produces:
% expanded geometry dataset

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK B — PHASE SPACE SAMPLING\n');
fprintf('=====================================\n');

rng(1);

dataset_new = [];

row_id = 1;

% =====================================
% CONFIGURATION
% =====================================

Pf_target = 0.2;

N_mcs = 5e4;

% =====================================
% CURVATURE SWEEP
% =====================================

fprintf('\n');
fprintf('--- CURVATURE SWEEP ---\n');

a_values = logspace(-1, 2, 15);

for i = 1:length(a_values)

    a = a_values(i);

    fprintf('Curvature case %d / %d\n', ...
        i, length(a_values));

    try

        % ---------------------------------
        % Problem
        % ---------------------------------

        b = calibrate_b(a, Pf_target, 'global');

        problem = build_problem(a, b, 'global');

        % ---------------------------------
        % Methods
        % ---------------------------------

        res_form = run_form(problem);

        res_sorm = run_sorm(problem);

        res_mcs = run_mcs(problem, N_mcs);

        % ---------------------------------
        % Geometry
        % ---------------------------------

        geometry = build_geometry_descriptor( ...
            res_form, ...
            res_sorm, ...
            res_mcs);

        % ---------------------------------
        % Store
        % ---------------------------------

        row = struct();

        row.study = 'phase_curvature';

        row.row_id = row_id;

        row.geometry = geometry;

        dataset_new = [dataset_new; row];

        row_id = row_id + 1;

    catch ME

        warning(ME.message);

    end

end

% =====================================
% TOPOLOGY SWEEP
% =====================================

fprintf('\n');
fprintf('--- TOPOLOGY SWEEP ---\n');

c_values = linspace(0.25, 4, 10);

for i = 1:length(c_values)

    c = c_values(i);

    fprintf('Topology case %d / %d\n', ...
        i, length(c_values));

    try

        % ---------------------------------
        % Problem
        % ---------------------------------

        b = calibrate_b_disconnected_c(c, Pf_target);

        problem = get_problem_disconnected_c(b, c);

        % ---------------------------------
        % Methods
        % ---------------------------------

        res_form = run_form(problem);

        res_sorm = run_sorm(problem);

        res_mcs = run_mcs(problem, N_mcs);

        res_multi = run_multipoint_form(problem);

        % ---------------------------------
        % Topology metrics
        % ---------------------------------

        capture_single = ...
            res_form.Pf / res_mcs.Pf;

        capture_multi = ...
            res_multi.Pf / res_mcs.Pf;

        topology = compute_topology_index( ...
            capture_single, ...
            capture_multi);

        % ---------------------------------
        % Geometry
        % ---------------------------------

        geometry = build_geometry_descriptor( ...
            res_form, ...
            res_sorm, ...
            res_mcs, ...
            topology);

        % ---------------------------------
        % Store
        % ---------------------------------

        row = struct();

        row.study = 'phase_topology';

        row.row_id = row_id;

        row.geometry = geometry;

        dataset_new = [dataset_new; row];

        row_id = row_id + 1;

    catch ME

        warning(ME.message);

    end

end

% =====================================
% RARE EVENT SWEEP
% =====================================

fprintf('\n');
fprintf('--- RARE EVENT SWEEP ---\n');

beta_values = [2 3 4 5 6];

for i = 1:length(beta_values)

    beta_target = beta_values(i);

    fprintf('Rare-event case %d / %d\n', ...
        i, length(beta_values));

    try

        % ---------------------------------
        % Problem
        % ---------------------------------

        problem = get_problem_synthetic_rare(beta_target);

        % ---------------------------------
        % Methods
        % ---------------------------------

        res_form = run_form(problem);

        res_mcs = run_mcs(problem, N_mcs);

        % ---------------------------------
        % Dummy SORM
        % ---------------------------------

        dummy_sorm = struct();

        dummy_sorm.kappa = NaN;

        dummy_sorm.Pf = NaN;

        % ---------------------------------
        % Geometry
        % ---------------------------------

        geometry = build_geometry_descriptor( ...
            res_form, ...
            dummy_sorm, ...
            res_mcs);

        % ---------------------------------
        % Store
        % ---------------------------------

        row = struct();

        row.study = 'phase_rare';

        row.row_id = row_id;

        row.geometry = geometry;

        dataset_new = [dataset_new; row];

        row_id = row_id + 1;

    catch ME

        warning(ME.message);

    end

end

% =====================================
% SAVE RAW PHASE DATA
% =====================================

if ~exist('results/phase_space/raw', 'dir')
    mkdir('results/phase_space/raw');
end

save( ...
    'results/phase_space/raw/data.mat', ...
    'dataset_new');

fprintf('\n');
fprintf('=====================================\n');
fprintf('PHASE SPACE SAMPLING COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated samples: %d\n', ...
    length(dataset_new));

end