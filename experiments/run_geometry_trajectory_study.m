function trajectories = run_geometry_trajectory_study()
% RUN_GEOMETRY_TRAJECTORY_STUDY
%
% BLOCK E:
% Dynamic Geometry Evolution Engine
%
% Constructs ordered geometry trajectories
% through controlled parameter continuation.
%
% Trajectory families:
%
% 1. Curvature evolution
% 2. Topology fragmentation evolution
% 3. Rare-event escalation
% 4. Coupled geometry evolution
%
% Produces:
% results/blockE/geometry_trajectories.mat

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK E — GEOMETRY TRAJECTORY STUDY\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% OUTPUT INITIALIZATION
% =====================================

trajectories = {};

traj_id = 1;

% =====================================
% CONFIGURATION
% =====================================

N_mcs = 5e4;

% =====================================
% =====================================
% TRAJECTORY 1
% CURVATURE EVOLUTION
% =====================================
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('TRAJECTORY 1 — CURVATURE EVOLUTION\n');
fprintf('-------------------------------------\n');

a_values = linspace(0.25, 6.0, 20);

trajectory = struct();

trajectory.name = 'curvature_evolution';

trajectory.type = 'curvature';

trajectory.lambda_name = 'a';

trajectory.lambda = a_values;

trajectory.states = [];

for k = 1:length(a_values)

    a = a_values(k);

    fprintf('Curvature step %d / %d\n', ...
        k, length(a_values));

    try

        % ---------------------------------
        % Problem
        % ---------------------------------

        b = 4.0;

        problem = get_problem_local_curvature(a, b);

        % ---------------------------------
        % Reliability methods
        % ---------------------------------

        res_form = run_form(problem);

        res_sorm = run_sorm(problem);

        res_mcs = run_mcs(problem, N_mcs);

        % ---------------------------------
        % Geometry descriptor
        % ---------------------------------

        G = build_geometry_descriptor( ...
            res_form, ...
            res_sorm, ...
            res_mcs);

        % ---------------------------------
        % Evolution metadata
        % ---------------------------------

        G.lambda = a;

        G.lambda_name = 'a';

        G.trajectory_id = traj_id;

        G.step_id = k;

        % ---------------------------------
        % Regime classification
        % ---------------------------------

        regime = classify_geometry_regime(G);

        G.regime_id = regime.id;

        G.regime_name = regime.name;

        % ---------------------------------
        % Append
        % ---------------------------------

        if isempty(trajectory.states)
            trajectory.states = G;
        else
            trajectory.states(end+1) = G;
        end

    catch ME

        warning(ME.message);

    end

end

trajectories{traj_id} = trajectory;

traj_id = traj_id + 1;

% =====================================
% =====================================
% TRAJECTORY 2
% TOPOLOGY EVOLUTION
% =====================================
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('TRAJECTORY 2 — TOPOLOGY EVOLUTION\n');
fprintf('-------------------------------------\n');

c_values = linspace(0.25, 4.0, 20);

trajectory = struct();

trajectory.name = 'topology_fragmentation';

trajectory.type = 'topology';

trajectory.lambda_name = 'c';

trajectory.lambda = c_values;

trajectory.states = [];

for k = 1:length(c_values)

    c = c_values(k);

    fprintf('Topology step %d / %d\n', ...
        k, length(c_values));

    try

        % ---------------------------------
        % Problem
        % ---------------------------------

        target_pf = 0.15;

        b = calibrate_b_disconnected_c( ...
            c, ...
            target_pf);

        problem = get_problem_disconnected_c(b, c);

        % ---------------------------------
        % Reliability methods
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
            capture_multi, ...
            2, ...
            c);

        % ---------------------------------
        % Geometry descriptor
        % ---------------------------------

        G = build_geometry_descriptor( ...
            res_form, ...
            res_sorm, ...
            res_mcs, ...
            topology);

        % ---------------------------------
        % Evolution metadata
        % ---------------------------------

        G.lambda = c;

        G.lambda_name = 'c';

        G.trajectory_id = traj_id;

        G.step_id = k;

        % ---------------------------------
        % Regime classification
        % ---------------------------------

        regime = classify_geometry_regime(G);

        G.regime_id = regime.id;

        G.regime_name = regime.name;

        % ---------------------------------
        % Append
        % ---------------------------------

        if isempty(trajectory.states)
            trajectory.states = G;
        else
            trajectory.states(end+1) = G;
        end

    catch ME

        warning(ME.message);

    end

end

trajectories{traj_id} = trajectory;

traj_id = traj_id + 1;

% =====================================
% =====================================
% TRAJECTORY 3
% RARE-EVENT EVOLUTION
% =====================================
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('TRAJECTORY 3 — RARE-EVENT EVOLUTION\n');
fprintf('-------------------------------------\n');

d_values = linspace(1.0, 5.0, 20);

trajectory = struct();

trajectory.name = 'rare_event_evolution';

trajectory.type = 'rare_event';

trajectory.lambda_name = 'd';

trajectory.lambda = d_values;

trajectory.states = [];

for k = 1:length(d_values)

    d = d_values(k);

    fprintf('Rare-event step %d / %d\n', ...
        k, length(d_values));

    try

        % ---------------------------------
        % Problem
        % ---------------------------------

        problem = get_problem_synthetic_rare(d);

        % ---------------------------------
        % Reliability methods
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
        % Geometry descriptor
        % ---------------------------------

        G = build_geometry_descriptor( ...
            res_form, ...
            dummy_sorm, ...
            res_mcs);

        % ---------------------------------
        % Evolution metadata
        % ---------------------------------

        G.lambda = d;

        G.lambda_name = 'd';

        G.trajectory_id = traj_id;

        G.step_id = k;

        % ---------------------------------
        % Regime classification
        % ---------------------------------

        regime = classify_geometry_regime(G);

        G.regime_id = regime.id;

        G.regime_name = regime.name;

        % ---------------------------------
        % Append
        % ---------------------------------

        if isempty(trajectory.states)
            trajectory.states = G;
        else
            trajectory.states(end+1) = G;
        end

    catch ME

        warning(ME.message);

    end

end

trajectories{traj_id} = trajectory;

traj_id = traj_id + 1;

% =====================================
% =====================================
% TRAJECTORY 4
% COUPLED GEOMETRY EVOLUTION
% =====================================
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('TRAJECTORY 4 — COUPLED EVOLUTION\n');
fprintf('-------------------------------------\n');

lambda_vals = linspace(0, 1, 20);

trajectory = struct();

trajectory.name = 'coupled_geometry_evolution';

trajectory.type = 'coupled';

trajectory.lambda_name = 'lambda';

trajectory.lambda = lambda_vals;

trajectory.states = [];

for k = 1:length(lambda_vals)

    lam = lambda_vals(k);

    fprintf('Coupled step %d / %d\n', ...
        k, length(lambda_vals));

    try

        % ---------------------------------
        % Coupled geometry evolution
        % ---------------------------------

        a = 0.5 + 4.0*lam;

        c = 2.5*lam;

        b = 3.5 - 0.5*lam;

        problem = get_problem_synthetic(a, b, c);

        % ---------------------------------
        % Reliability methods
        % ---------------------------------

        res_form = run_form(problem);

        res_sorm = run_sorm(problem);

        res_mcs = run_mcs(problem, N_mcs);

        % ---------------------------------
        % Geometry descriptor
        % ---------------------------------

        G = build_geometry_descriptor( ...
            res_form, ...
            res_sorm, ...
            res_mcs);

        % ---------------------------------
        % Evolution metadata
        % ---------------------------------

        G.lambda = lam;

        G.lambda_name = 'lambda';

        G.a = a;

        G.b = b;

        G.c = c;

        G.trajectory_id = traj_id;

        G.step_id = k;

        % ---------------------------------
        % Regime classification
        % ---------------------------------

        regime = classify_geometry_regime(G);

        G.regime_id = regime.id;

        G.regime_name = regime.name;

        % ---------------------------------
        % Append
        % ---------------------------------

        if isempty(trajectory.states)
            trajectory.states = G;
        else
            trajectory.states(end+1) = G;
        end

    catch ME

        warning(ME.message);

    end

end

trajectories{traj_id} = trajectory;

% =====================================
% SAVE
% =====================================

if ~exist('results/blockE', 'dir')
    mkdir('results/blockE');
end

save( ...
    'results/blockE/geometry_trajectories.mat', ...
    'trajectories');

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK E TRAJECTORIES COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated trajectories: %d\n', ...
    length(trajectories));

end