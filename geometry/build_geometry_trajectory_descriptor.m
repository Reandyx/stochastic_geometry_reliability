function descriptors = build_geometry_trajectory_descriptor(varargin)
% BUILD_GEOMETRY_TRAJECTORY_DESCRIPTOR
%
% BLOCK E:
% Dynamic geometry trajectory interpretation
%
% Can be used in TWO modes:
%
% MODE 1:
% descriptors = build_geometry_trajectory_descriptor()
%
% Automatically loads:
% results/blockE/geometry_trajectories.mat
%
% and analyzes ALL trajectories.
%
% MODE 2:
% descriptor = build_geometry_trajectory_descriptor(trajectory)
%
% analyzes a SINGLE trajectory.

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK E — TRAJECTORY DESCRIPTORS\n');
fprintf('=====================================\n');

% =====================================
% LOAD INPUT
% =====================================

if nargin == 0

    fprintf('\nLoading trajectories...\n');

    S = load( ...
        'results/blockE/geometry_trajectories.mat');

    trajectories = S.trajectories;

else

    trajectories = {varargin{1}};

end

% =====================================
% INITIALIZE OUTPUT
% =====================================

descriptors = {};

% =====================================
% LOOP THROUGH TRAJECTORIES
% =====================================

for t = 1:length(trajectories)

    fprintf('\n');
    fprintf('-------------------------------------\n');
    fprintf('TRAJECTORY %d\n', t);
    fprintf('-------------------------------------\n');

    trajectory = trajectories{t};

    % =====================================
    % EXTRACT STATES
    % =====================================

    states = trajectory.states;

    N = length(states);

    % =====================================
    % INITIALIZE ARRAYS
    % =====================================

    gamma = NaN(N,1);

    topology = NaN(N,1);

    form_error = NaN(N,1);

    condH = NaN(N,1);

    beta = NaN(N,1);

    regime_id = NaN(N,1);

    lambda = NaN(N,1);

    % =====================================
    % EXTRACT EVOLUTION
    % =====================================

    for i = 1:N

        G = states(i);

        gamma(i) = G.gamma_max;

        topology(i) = G.topology_index;

        form_error(i) = G.form_error;

        condH(i) = G.cond_H;

        beta(i) = G.beta;

        regime_id(i) = G.regime_id;

        lambda(i) = G.lambda;

    end

    % =====================================
    % HANDLE NaNs
    % =====================================

    topology(isnan(topology)) = 0;

    gamma(isnan(gamma)) = 0;

    form_error(isnan(form_error)) = 0;

    condH(isnan(condH)) = 0;

    % =====================================
    % REGIME MIGRATION
    % =====================================

    regime_changes = ...
        sum(abs(diff(regime_id)) > 0);

    regime_sequence = ...
        regime_id(:)';

    % =====================================
    % TOPOLOGY EVOLUTION
    % =====================================

    if N >= 2

        dT = diff(topology);

        topology_acceleration = ...
            max(abs(dT));

        topology_growth = ...
            topology(end) - topology(1);

    else

        topology_acceleration = NaN;

        topology_growth = NaN;

    end

    % =====================================
    % CURVATURE EVOLUTION
    % =====================================

    if N >= 2

        dgamma = diff(gamma);

        curvature_acceleration = ...
            max(abs(dgamma));

        curvature_growth = ...
            gamma(end) - gamma(1);

    else

        curvature_acceleration = NaN;

        curvature_growth = NaN;

    end

    % =====================================
    % ERROR ESCALATION
    % =====================================

    if N >= 2

        derror = diff(form_error);

        instability_acceleration = ...
            max(abs(derror));

        error_growth = ...
            form_error(end) - form_error(1);

    else

        instability_acceleration = NaN;

        error_growth = NaN;

    end

    % =====================================
    % CONDITIONING ESCALATION
    % =====================================

    if N >= 2

        dcond = diff(condH);

        conditioning_growth = ...
            max(abs(dcond));

    else

        conditioning_growth = NaN;

    end

    % =====================================
    % CATASTROPHIC ONSET
    % =====================================

    idx_cat = find(regime_id == 4, 1);

    if isempty(idx_cat)

        catastrophic_onset = false;

        catastrophic_lambda = NaN;

        catastrophic_step = NaN;

    else

        catastrophic_onset = true;

        catastrophic_lambda = lambda(idx_cat);

        catastrophic_step = idx_cat;

    end

    % =====================================
    % TRANSITION CORRIDOR RESIDENCE
    % =====================================

    transition_mask = ...
        (gamma > 0.3 & gamma < 1.0) | ...
        (topology > 0.05 & topology < 0.25);

    corridor_residence = ...
        mean(transition_mask);

    % =====================================
    % INSTABILITY POTENTIAL
    % =====================================

    instability_potential = ...
        gamma + topology + ...
        log10(1 + abs(condH));

    mean_instability = ...
        mean(instability_potential, ...
        'omitnan');

    max_instability = ...
        max(instability_potential);

    % =====================================
    % TRAJECTORY LENGTH
    % =====================================

    trajectory_length = 0;

    for i = 2:N

        dg = gamma(i) - gamma(i-1);

        dt = topology(i) - topology(i-1);

        trajectory_length = ...
            trajectory_length + ...
            sqrt(dg^2 + dt^2);

    end

    % =====================================
    % BUILD DESCRIPTOR
    % =====================================

    descriptor = struct();

    descriptor.name = trajectory.name;

    descriptor.type = trajectory.type;

    descriptor.N = N;

    descriptor.lambda = lambda;

    descriptor.gamma = gamma;

    descriptor.topology = topology;

    descriptor.form_error = form_error;

    descriptor.condH = condH;

    descriptor.beta = beta;

    descriptor.regime_id = regime_id;

    descriptor.regime_sequence = ...
        regime_sequence;

    descriptor.regime_changes = ...
        regime_changes;

    descriptor.topology_growth = ...
        topology_growth;

    descriptor.topology_acceleration = ...
        topology_acceleration;

    descriptor.curvature_growth = ...
        curvature_growth;

    descriptor.curvature_acceleration = ...
        curvature_acceleration;

    descriptor.error_growth = ...
        error_growth;

    descriptor.instability_acceleration = ...
        instability_acceleration;

    descriptor.conditioning_growth = ...
        conditioning_growth;

    descriptor.catastrophic_onset = ...
        catastrophic_onset;

    descriptor.catastrophic_lambda = ...
        catastrophic_lambda;

    descriptor.catastrophic_step = ...
        catastrophic_step;

    descriptor.corridor_residence = ...
        corridor_residence;

    descriptor.mean_instability = ...
        mean_instability;

    descriptor.max_instability = ...
        max_instability;

    descriptor.trajectory_length = ...
        trajectory_length;

    % =====================================
    % STORE
    % =====================================

    descriptors{t} = descriptor;

    % =====================================
    % PRINT SUMMARY
    % =====================================

    fprintf('Trajectory: %s\n', ...
        descriptor.name);

    fprintf('Regime changes           : %d\n', ...
        descriptor.regime_changes);

    fprintf('Topology growth          : %.4f\n', ...
        descriptor.topology_growth);

    fprintf('Curvature growth         : %.4f\n', ...
        descriptor.curvature_growth);

    fprintf('Error growth             : %.4f\n', ...
        descriptor.error_growth);

    fprintf('Corridor residence       : %.4f\n', ...
        descriptor.corridor_residence);

    fprintf('Mean instability         : %.4f\n', ...
        descriptor.mean_instability);

    fprintf('Trajectory length        : %.4f\n', ...
        descriptor.trajectory_length);

    if descriptor.catastrophic_onset

        fprintf('Catastrophic onset at λ = %.4f\n', ...
            descriptor.catastrophic_lambda);

    else

        fprintf('No catastrophic onset detected.\n');

    end

end

% =====================================
% SAVE
% =====================================

save( ...
    'results/blockE/trajectory_descriptors.mat', ...
    'descriptors');

fprintf('\n');
fprintf('=====================================\n');
fprintf('TRAJECTORY DESCRIPTORS COMPLETE\n');
fprintf('=====================================\n');

end