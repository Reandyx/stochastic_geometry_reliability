function results = run_transition_analysis()
% RUN_TRANSITION_ANALYSIS
%
% Block C:
% Geometry-validity transition analysis
%
% Studies:
% - regime transitions
% - fragmentation onset
% - curvature transition behavior
% - validity boundaries

clc;

fprintf('\n');
fprintf('=====================================\n');
fprintf('BLOCK C — TRANSITION ANALYSIS\n');
fprintf('=====================================\n');

% =====================================
% LOAD DATABASE
% =====================================

S = load('results/final/geometryDB_v2.mat');

geometryDB = S.geometryDB;

N = length(geometryDB);

fprintf('Loaded states: %d\n', N);

% =====================================
% EXTRACT VARIABLES
% =====================================

gamma = [geometryDB.gamma_max];

topology = [geometryDB.topology_index];

form_error = [geometryDB.form_error];

beta = [geometryDB.beta];

%condH = [geometryDB.cond_H];

regime_id = [geometryDB.regime_id];

capture_ratio = [geometryDB.capture_ratio];

% =====================================
% INITIALIZE
% =====================================

results = struct();

% =====================================
% CURVATURE TRANSITION
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('CURVATURE TRANSITIONS\n');
fprintf('-------------------------------------\n');

gamma_sorted = sort(gamma);

tmp = sortrows([(1:N)' gamma(:)], 2);

idx_sort = tmp(:,1);

error_sorted = form_error(idx_sort);

% Smooth transition profile
error_smooth = movmean(error_sorted, 5);

% Approximate onset threshold
idx_transition = ...
    find(error_smooth > 0.3, 1);

if ~isempty(idx_transition)

    gamma_transition = ...
        gamma_sorted(idx_transition);

else

    gamma_transition = NaN;

end

results.curvature.gamma_transition = ...
    gamma_transition;

fprintf('Curvature transition gamma = %.4f\n', ...
    gamma_transition);

% =====================================
% TOPOLOGY TRANSITION
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('TOPOLOGY TRANSITIONS\n');
fprintf('-------------------------------------\n');

topology_sorted = sort(topology);

tmp2 = sortrows([(1:N)' topology(:)], 2);

idx_sort2 = tmp2(:,1);

capture_sorted = capture_ratio(idx_sort2);

capture_smooth = movmean(capture_sorted, 3);

idx_frag = ...
    find(capture_smooth < 0.8, 1);

if ~isempty(idx_frag)

    topology_transition = ...
        topology_sorted(idx_frag);

else

    topology_transition = NaN;

end

results.topology.fragmentation_transition = ...
    topology_transition;

fprintf('Fragmentation onset topology = %.4f\n', ...
    topology_transition);

% =====================================
% CATASTROPHIC TRANSITION
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('CATASTROPHIC TRANSITIONS\n');
fprintf('-------------------------------------\n');

idx_cat = regime_id == 4;

if any(idx_cat)

    gamma_cat = mean(gamma(idx_cat), ...
        'omitnan');

    topology_cat = mean(topology(idx_cat), ...
        'omitnan');

else

    gamma_cat = NaN;

    topology_cat = NaN;

end

results.catastrophic.mean_gamma = ...
    gamma_cat;

results.catastrophic.mean_topology = ...
    topology_cat;

fprintf('Mean catastrophic gamma    = %.4f\n', ...
    gamma_cat);

fprintf('Mean catastrophic topology = %.4f\n', ...
    topology_cat);

% =====================================
% RARE-EVENT TRANSITION
% =====================================

fprintf('\n');
fprintf('-------------------------------------\n');
fprintf('RARE-EVENT TRANSITIONS\n');
fprintf('-------------------------------------\n');

beta_transition = mean(beta(form_error > 0.5), ...
    'omitnan');

results.rare.beta_transition = ...
    beta_transition;

fprintf('Rare-event transition beta = %.4f\n', ...
    beta_transition);

% =====================================
% SAVE
% =====================================

save( ...
    'results/final/transition_analysis.mat', ...
    'results');

fprintf('\n');
fprintf('=====================================\n');
fprintf('TRANSITION ANALYSIS COMPLETE\n');
fprintf('=====================================\n');

end