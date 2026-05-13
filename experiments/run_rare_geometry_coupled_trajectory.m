function trajectories = run_rare_geometry_coupled_trajectory()
% RUN_RARE_GEOMETRY_COUPLED_TRAJECTORY
%
% BLOCK E — E5 STRENGTHENING
%
% Studies:
% rare-event amplification of
% geometry instability mechanisms
%
% Coupled evolution:
% - beta increase
% - topology fragmentation
% - curvature escalation
%
% Goal:
% determine whether rare-event scaling
% amplifies dynamic instability behavior

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK E — RARE-GEOMETRY COUPLING\n');
fprintf('=====================================\n');

rng(1);

% =====================================
% CONFIGURATION
% =====================================

N_steps = 24;

lambda = linspace(0,1,N_steps);

target_pf = 0.12;

N_mcs = 5e4;

trajectory = struct();

trajectory.name = ...
    'rare_geometry_coupled';

trajectory.lambda = lambda;

trajectory.states = [];

% =====================================
% EVOLUTION PARAMETERS
% =====================================

% Rare-event scaling
beta_shift = linspace(1.5,5.5,N_steps);

% Topology evolution
c_values = linspace(0.25,3.5,N_steps);

% Curvature escalation
a_values = linspace(0.5,8,N_steps);

% =====================================
% MAIN LOOP
% =====================================

for k = 1:N_steps

    fprintf('Coupled rare-event step %d / %d\n', ...
        k, N_steps);

    % ---------------------------------
    % Parameters
    % ---------------------------------

    beta_target = beta_shift(k);

    c = c_values(k);

    a = a_values(k);

    % ---------------------------------
    % Dynamic disconnected problem
    % ---------------------------------

    b = calibrate_b_disconnected_c( ...
        c, ...
        target_pf);

    problem = get_problem_disconnected_c(b, c);

    % Inject curvature escalation
    problem.a = a;

    % Rare-event geometric drift
    drift = 0.2 * beta_target;

    original_gfun = problem.gfun;

    problem.gfun = @(U) ...
        original_gfun(U - drift);

    % ---------------------------------
    % Reliability methods
    % ---------------------------------

    res_form = run_form(problem);

    res_sorm = run_sorm(problem);

    res_mcs = run_mcs(problem, N_mcs);

    % ---------------------------------
    % Multipoint topology
    % ---------------------------------

    try

        res_multi = ...
            run_multipoint_form(problem);

        capture_single = ...
            res_form.Pf / res_mcs.Pf;

        capture_multi = ...
            res_multi.Pf / res_mcs.Pf;

        topology = ...
            compute_topology_index( ...
                capture_single, ...
                capture_multi);

    catch

        topology = struct();

        topology.topology_index = NaN;

        topology.capture_ratio = NaN;

    end

    % ---------------------------------
    % Geometry descriptor
    % ---------------------------------

    geometry = build_geometry_descriptor( ...
        res_form, ...
        res_sorm, ...
        res_mcs, ...
        topology);

    % ---------------------------------
    % Store state
    % ---------------------------------

    state = struct();

    state.lambda = lambda(k);

    state.beta_target = beta_target;

    state.c = c;

    state.a = a;

    state.geometry = geometry;

    state.form = res_form;

    state.sorm = res_sorm;

    state.mcs = res_mcs;

    trajectory.states = ...
        [trajectory.states; state];

end

% =====================================
% SAVE
% =====================================

if ~exist('results/blockE', 'dir')
    mkdir('results/blockE');
end

trajectories = trajectory;

save( ...
    'results/blockE/rare_geometry_coupled.mat', ...
    'trajectories');

fprintf('\n');
fprintf('=====================================\n');
fprintf('RARE-GEOMETRY COUPLED TRAJECTORY COMPLETE\n');
fprintf('=====================================\n');

fprintf('Generated states: %d\n', ...
    length(trajectory.states));

end