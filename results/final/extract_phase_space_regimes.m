function regimes = extract_phase_space_regimes()
% EXTRACT_PHASE_SPACE_REGIMES
%
% Block B:
% Geometry regime extraction
%
% Partitions geometry phase-space into:
%
% - asymptotically valid
% - curvature dominated
% - topology dominated
% - catastrophic breakdown

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('EXTRACTING PHASE-SPACE REGIMES\n');
fprintf('=====================================\n');

% =====================================
% LOAD MASTER DATASET
% =====================================

S = load('results/final/geometry_master_dataset.mat');

geometry_data = S.geometry_master;

N = length(geometry_data);

% =====================================
% THRESHOLDS
% =====================================
%
% Initial exploratory thresholds
%
% Can later become:
% - statistically calibrated
% - clustered
% - learned automatically
%

gamma_threshold = 0.5;

topology_threshold = 0.1;

error_threshold = 0.5;

% =====================================
% INITIALIZE
% =====================================

regimes = struct();

regimes.asymptotic_valid = [];
regimes.curvature_dominated = [];
regimes.topology_dominated = [];
regimes.catastrophic = [];

% =====================================
% CLASSIFY GEOMETRY STATES
% =====================================

for i = 1:N

    G = geometry_data(i);

    gamma = G.gamma_max;

    topology = G.topology_index;

    error = G.form_error;

    % ---------------------------------
    % Handle connected cases
    % ---------------------------------

    if isnan(topology)
        topology = 0;
    end

    % =================================
    % REGIME 1
    % Asymptotically valid
    % =================================

    if gamma < gamma_threshold && ...
       topology < topology_threshold && ...
       error < error_threshold

        regimes.asymptotic_valid = ...
            [regimes.asymptotic_valid; i];

    % =================================
    % REGIME 2
    % Curvature dominated
    % =================================

    elseif gamma >= gamma_threshold && ...
           topology < topology_threshold

        regimes.curvature_dominated = ...
            [regimes.curvature_dominated; i];

    % =================================
    % REGIME 3
    % Topology dominated
    % =================================

    elseif topology >= topology_threshold && ...
           error < error_threshold

        regimes.topology_dominated = ...
            [regimes.topology_dominated; i];

    % =================================
    % REGIME 4
    % Catastrophic breakdown
    % =================================

    elseif error >= error_threshold

        regimes.catastrophic = ...
            [regimes.catastrophic; i];

    end

end

% =====================================
% SUMMARY
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('REGIME COUNTS\n');
fprintf('-------------------------------------\n');

fprintf('Asymptotically valid : %d\n', ...
    length(regimes.asymptotic_valid));

fprintf('Curvature dominated  : %d\n', ...
    length(regimes.curvature_dominated));

fprintf('Topology dominated   : %d\n', ...
    length(regimes.topology_dominated));

fprintf('Catastrophic         : %d\n', ...
    length(regimes.catastrophic));

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/phase_space_regimes.mat', ...
    'regimes');

fprintf('\n');
fprintf('Regime extraction complete.\n');

end